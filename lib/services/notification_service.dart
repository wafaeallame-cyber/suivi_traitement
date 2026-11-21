import 'dart:async';
import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../data/database_helper.dart';
import '../data/traitement_repository.dart';
import 'stock_notification_service.dart';

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  DartPluginRegistrant.ensureInitialized();
  unawaited(NotificationService.handleNotificationResponse(response));
}

class NotificationService {
  static final FlutterLocalNotificationsPlugin notifications =
      FlutterLocalNotificationsPlugin();

  static const String _enabledKey = 'notifications_enabled';
  static const String _soundKey = 'notifications_sound';
  static const String _vibrationKey = 'notifications_vibration';
  static const String _advanceKey = 'notifications_advance';

  static const String _legacyTreatmentPayload = 'traitement_rappel';
  static const String _treatmentPayloadPrefix = 'traitement_rappel:';

  static const String _actionPris = 'pris';
  static const String _actionReporter = 'reporter';
  static const String _actionIgnorer = 'ignorer';

  static const int _treatmentNotificationIdBase = 1000000000;

  static bool enabled = true;
  static bool sound = true;
  static bool vibration = true;
  static int advanceMinutes = 0;

  static String _snoozeKeyForDose(int priseId) {
    return 'snooze_dose_$priseId';
  }

  static String _translate(
    String language, {
    required String ar,
    required String fr,
    required String en,
  }) {
    switch (language) {
      case 'ar':
        return ar;
      case 'en':
        return en;
      default:
        return fr;
    }
  }

  static Future<String> _getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final language = prefs.getString('language') ?? 'fr';

    if (language == 'ar' || language == 'en' || language == 'fr') {
      return language;
    }

    return 'fr';
  }

  static int _notificationIdForDose(int priseId) {
    return _treatmentNotificationIdBase + priseId;
  }

  static String _payloadForDose(int priseId) {
    return '$_treatmentPayloadPrefix$priseId';
  }

  static int? _priseIdFromPayload(String? payload) {
    if (payload == null ||
        !payload.startsWith(_treatmentPayloadPrefix)) {
      return null;
    }

    return int.tryParse(
      payload.substring(_treatmentPayloadPrefix.length),
    );
  }

  static Future<void> _initializeTimezone() async {
    tz.initializeTimeZones();

    try {
      final timeZoneName =
          await FlutterTimezone.getLocalTimezone();

      final locationName =
          timeZoneName == 'GMT' || timeZoneName == 'UTC'
              ? 'Africa/Casablanca'
              : timeZoneName;

      tz.setLocalLocation(tz.getLocation(locationName));

      debugPrint('PHONE TIMEZONE: $timeZoneName');
      debugPrint('APP TIMEZONE: $locationName');
    } catch (e) {
      tz.setLocalLocation(tz.getLocation('Africa/Casablanca'));
      debugPrint('TIMEZONE FALLBACK: Africa/Casablanca');
      debugPrint('TIMEZONE ERROR: $e');
    }

    debugPrint('PHONE NOW: ${tz.TZDateTime.now(tz.local)}');
  }

  static Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    enabled = prefs.getBool(_enabledKey) ?? true;
    sound = prefs.getBool(_soundKey) ?? true;
    vibration = prefs.getBool(_vibrationKey) ?? true;
    advanceMinutes = prefs.getInt(_advanceKey) ?? 0;
  }

  static Future<void> init() async {
    await _initializeTimezone();
    await loadSettings();

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );

    await notifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        unawaited(handleNotificationResponse(response));
      },
      onDidReceiveBackgroundNotificationResponse:
          notificationTapBackground,
    );

    final android = notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await android?.requestNotificationsPermission();
    await android?.requestExactAlarmsPermission();

    if (enabled) {
      await refreshReminders();
    }
  }

  static List<AndroidNotificationAction> _notificationActions(
    String language,
  ) {
    return [
      AndroidNotificationAction(
        _actionPris,
        _translate(
          language,
          ar: 'تم التناول',
          fr: 'Pris',
          en: 'Taken',
        ),
        cancelNotification: true,
      ),
      AndroidNotificationAction(
        _actionReporter,
        _translate(
          language,
          ar: 'تأجيل 10 دقائق',
          fr: 'Reporter 10 min',
          en: 'Snooze 10 min',
        ),
        cancelNotification: true,
      ),
      AndroidNotificationAction(
        _actionIgnorer,
        _translate(
          language,
          ar: 'تجاهل',
          fr: 'Ignorer',
          en: 'Dismiss',
        ),
        cancelNotification: true,
      ),
    ];
  }

  static NotificationDetails _treatmentNotificationDetails(
    String language,
  ) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'traitement_channel',
        _translate(
          language,
          ar: 'تذكيرات العلاج',
          fr: 'Rappels de traitement',
          en: 'Treatment reminders',
        ),
        channelDescription: _translate(
          language,
          ar: 'تذكيرات بمواعيد تناول الأدوية',
          fr: 'Rappels pour les médicaments',
          en: 'Medication reminders',
        ),
        importance: Importance.max,
        priority: Priority.high,
        playSound: sound,
        enableVibration: vibration,
        actions: _notificationActions(language),
      ),
    );
  }

  static Future<bool> _canScheduleExact() async {
    final android = notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    return await android?.canScheduleExactNotifications() ?? false;
  }

  static Future<void> _cancelTreatmentReminders() async {
    final pending =
        await notifications.pendingNotificationRequests();

    for (final notification in pending) {
      final payload = notification.payload;

      final isTreatmentReminder =
          payload == _legacyTreatmentPayload ||
          (payload?.startsWith(_treatmentPayloadPrefix) ?? false);

      if (isTreatmentReminder) {
        await notifications.cancel(id: notification.id);
      }
    }
  }

  static Future<void> setEnabled(bool value) async {
    enabled = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, value);

    if (value) {
      await refreshReminders(forceReschedule: true);
    } else {
      await _cancelTreatmentReminders();
      await StockNotificationService.cancelAll();
    }
  }

  static Future<void> setSound(bool value) async {
    sound = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundKey, value);

    if (enabled) {
      await refreshReminders(forceReschedule: true);
    }
  }

  static Future<void> setVibration(bool value) async {
    vibration = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_vibrationKey, value);

    if (enabled) {
      await refreshReminders(forceReschedule: true);
    }
  }

  static Future<void> setAdvanceMinutes(int value) async {
    advanceMinutes = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_advanceKey, value);

    if (enabled) {
      await refreshReminders(forceReschedule: true);
    }
  }

  /// يحدّث التذكيرات مع الحفاظ على وقت التأجيل.
  static Future<void> refreshReminders({
    bool forceReschedule = false,
  }) async {
    if (!enabled) {
      await _cancelTreatmentReminders();
      await StockNotificationService.cancelAll();
      return;
    }

    final language = await _getLanguage();
    final prefs = await SharedPreferences.getInstance();
    final db = await DatabaseHelper.instance.database;

    final rows = await db.rawQuery('''
      SELECT
        p.id AS prise_id,
        p.date_heure AS date_heure,
        p.statut AS statut,
        t.dose AS dose,
        t.actif AS actif,
        m.nom AS medicament_nom
      FROM prise_planifiee p
      INNER JOIN traitement t
        ON t.id = p.traitement_id
      INNER JOIN medicament m
        ON m.id = t.medicament_id
      WHERE
        t.actif = 1
        AND p.statut = 'planifiee'
      ORDER BY p.date_heure ASC
    ''');

    final now = tz.TZDateTime.now(tz.local);
    final canExact = await _canScheduleExact();

    final pending =
        await notifications.pendingNotificationRequests();

    final pendingById = {
      for (final notification in pending)
        notification.id: notification,
    };

    final expectedIds = <int>{};

    for (final row in rows) {
      final priseId = (row['prise_id'] as num?)?.toInt();
      final dateString = row['date_heure']?.toString();
      final medicament = row['medicament_nom']?.toString();
      final dose = row['dose']?.toString();

      if (priseId == null ||
          dateString == null ||
          medicament == null ||
          dose == null) {
        continue;
      }

      final dateHeure = DateTime.tryParse(dateString);

      if (dateHeure == null) continue;

      final originalDate = tz.TZDateTime.from(
        dateHeure,
        tz.local,
      ).subtract(Duration(minutes: advanceMinutes));

      // Diagnostic temporaire du توقيت الجرعة
      debugPrint('DOSE ID: $priseId');
      debugPrint('SAVED DATE: $dateString');
      debugPrint('SCHEDULED DATE: $originalDate');

      final snoozeKey = _snoozeKeyForDose(priseId);
      final snoozeTimestamp = prefs.getInt(snoozeKey);

      late final tz.TZDateTime scheduledDate;

      if (snoozeTimestamp != null) {
        final snoozeDate = tz.TZDateTime.from(
          DateTime.fromMillisecondsSinceEpoch(snoozeTimestamp),
          tz.local,
        );

        if (snoozeDate.isAfter(now)) {
          scheduledDate = snoozeDate;
        } else {
          await prefs.remove(snoozeKey);
          scheduledDate = originalDate;
        }
      } else {
        scheduledDate = originalDate;
      }

      if (!scheduledDate.isAfter(now)) continue;

      final notificationId = _notificationIdForDose(priseId);
      final payload = _payloadForDose(priseId);

      final title = _translate(
        language,
        ar: 'تذكير: $medicament',
        fr: 'Rappel : $medicament',
        en: 'Reminder: $medicament',
      );

      final body = _translate(
        language,
        ar: 'حان موعد تناول الجرعة: $dose',
        fr: 'Prenez votre dose : $dose',
        en: 'It is time to take your dose: $dose',
      );

      expectedIds.add(notificationId);

      final existing = pendingById[notificationId];

      final unchanged = existing != null &&
          existing.payload == payload &&
          existing.title == title &&
          existing.body == body;

      if (unchanged && !forceReschedule) {
        continue;
      }

      if (existing != null) {
        await notifications.cancel(id: notificationId);
      }

      await notifications.zonedSchedule(
        id: notificationId,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: _treatmentNotificationDetails(language),
        payload: payload,
        androidScheduleMode: canExact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }

    for (final notification in pending) {
      final payload = notification.payload;

      final isTreatmentReminder =
          payload == _legacyTreatmentPayload ||
          (payload?.startsWith(_treatmentPayloadPrefix) ?? false);

      if (isTreatmentReminder &&
          !expectedIds.contains(notification.id)) {
        await notifications.cancel(id: notification.id);
      }
    }

    await StockNotificationService.refreshAll();
  }

  static Future<void> programmerRappels({
    required int traitementId,
    required String medicament,
    required String dose,
    required List<String> horaires,
    required DateTime dateDebut,
    required int dureeJours,
  }) async {
    await refreshReminders();
  }

  static Future<Map<String, Object?>?> _getDoseDetails(
    int priseId,
  ) async {
    final db = await DatabaseHelper.instance.database;

    final rows = await db.rawQuery(
      '''
      SELECT
        p.id AS prise_id,
        p.statut AS statut,
        t.dose AS dose,
        m.nom AS medicament_nom
      FROM prise_planifiee p
      INNER JOIN traitement t
        ON t.id = p.traitement_id
      INNER JOIN medicament m
        ON m.id = t.medicament_id
      WHERE p.id = ?
      LIMIT 1
      ''',
      [priseId],
    );

    if (rows.isEmpty) return null;

    return rows.first;
  }

  static Future<void> handleNotificationResponse(
    NotificationResponse response,
  ) async {
    try {
      final priseId = _priseIdFromPayload(response.payload);

      if (priseId == null) return;

      await _initializeTimezone();
      await loadSettings();

      final prefs = await SharedPreferences.getInstance();
      final notificationId = _notificationIdForDose(priseId);
      final snoozeKey = _snoozeKeyForDose(priseId);
      final actionId = response.actionId;

      if (actionId == _actionIgnorer) {
        await notifications.cancel(id: notificationId);
        await prefs.remove(snoozeKey);
        return;
      }

      final doseDetails = await _getDoseDetails(priseId);

      if (doseDetails == null) {
        await notifications.cancel(id: notificationId);
        await prefs.remove(snoozeKey);
        return;
      }

      final statut = doseDetails['statut']?.toString();

      if (statut != 'planifiee') {
        await notifications.cancel(id: notificationId);
        await prefs.remove(snoozeKey);
        return;
      }

      if (actionId == _actionPris) {
        final repository = TraitementRepository();

        await repository.changerStatut(
          priseId,
          'prise',
        );

        await notifications.cancel(id: notificationId);
        await prefs.remove(snoozeKey);
        await refreshReminders();

        return;
      }

      if (actionId == _actionReporter) {
        await _reporterDose(
          priseId: priseId,
          doseDetails: doseDetails,
        );
      }
    } catch (e, stackTrace) {
      debugPrint('NOTIFICATION ACTION ERROR: $e');
      debugPrint('$stackTrace');
    }
  }

  static Future<void> _reporterDose({
    required int priseId,
    required Map<String, Object?> doseDetails,
  }) async {
    if (!enabled) return;

    final language = await _getLanguage();

    final medicament = doseDetails['medicament_nom']?.toString() ??
        _translate(
          language,
          ar: 'دواء',
          fr: 'Médicament',
          en: 'Medication',
        );

    final dose = doseDetails['dose']?.toString() ?? '';

    final canExact = await _canScheduleExact();

    final nouvelleDate = tz.TZDateTime.now(tz.local).add(
      const Duration(minutes: 10),
    );

    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(
      _snoozeKeyForDose(priseId),
      nouvelleDate.millisecondsSinceEpoch,
    );

    final title = _translate(
      language,
      ar: 'تذكير: $medicament',
      fr: 'Rappel : $medicament',
      en: 'Reminder: $medicament',
    );

    final body = _translate(
      language,
      ar: 'حان موعد تناول الجرعة: $dose',
      fr: 'Prenez votre dose : $dose',
      en: 'It is time to take your dose: $dose',
    );

    await notifications.zonedSchedule(
      id: _notificationIdForDose(priseId),
      title: title,
      body: body,
      scheduledDate: nouvelleDate,
      notificationDetails: _treatmentNotificationDetails(language),
      payload: _payloadForDose(priseId),
      androidScheduleMode: canExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}