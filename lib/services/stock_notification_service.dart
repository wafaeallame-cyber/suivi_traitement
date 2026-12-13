
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/database_helper.dart';
import 'notification_service.dart';

class StockNotificationService {
  static const String _payloadPrefix = 'stock_alert:';
  static const String _testPayloadPrefix = 'stock_alert_test:';
  static const String _preferencePrefix = 'stock_alert_date_';
  static const int _notificationIdBase = 2000000000;
  static const int _testNotificationId = 1999999999;

  static String get _userId =>
      DatabaseHelper.instance.currentUserId;

  static String _payloadForMedication(
    String userId,
    int medicamentId,
  ) {
    return '$_payloadPrefix$userId:$medicamentId';
  }

  static String _preferenceKey(
    String userId,
    int medicamentId,
  ) {
    return '$_preferencePrefix${userId}_$medicamentId';
  }

  static bool _belongsToUser(
    String? payload,
    String userId,
  ) {
    return payload?.startsWith('$_payloadPrefix$userId:') ??
        false;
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

  static int _notificationId(int medicamentId) {
    return _notificationIdBase + medicamentId;
  }

  static String _channelName(String language) {
    return _translate(
      language,
      ar: 'تنبيهات المخزون',
      fr: 'Alertes de stock',
      en: 'Stock alerts',
    );
  }

  static String _channelDescription(String language) {
    return _translate(
      language,
      ar: 'تنبيهات انخفاض مخزون الأدوية',
      fr: 'Alertes lorsque le stock de médicaments est bas',
      en: 'Alerts when medication stock is low',
    );
  }

  static NotificationDetails _notificationDetails(String language) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'stock_channel',
        _channelName(language),
        channelDescription: _channelDescription(language),
        importance: Importance.max,
        priority: Priority.high,
        playSound: NotificationService.sound,
        enableVibration: NotificationService.vibration,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: NotificationService.sound,
      ),
    );
  }

  /// إرسال إشعار تجريبي دون تغيير المخزون أو قاعدة البيانات.
  static Future<bool> showTestNotification(
    String medicamentNom,
  ) async {
    if (!NotificationService.enabled) {
      return false;
    }

    final userId = _userId;
    final language = await _getLanguage();

    await NotificationService.notifications.show(
      id: _testNotificationId,
      title: _translate(
        language,
        ar: 'اختبار تنبيه المخزون',
        fr: 'Test de l’alerte de stock',
        en: 'Stock alert test',
      ),
      body: _translate(
        language,
        ar: 'هذا إشعار تجريبي للدواء $medicamentNom. لم يتم تغيير المخزون.',
        fr: 'Ceci est une notification de test pour le médicament $medicamentNom. Le stock n’a pas été modifié.',
        en: 'This is a test notification for $medicamentNom. The stock has not been changed.',
      ),
      notificationDetails: _notificationDetails(language),
      payload: '$_testPayloadPrefix$userId',
    );

    return true;
  }

  static Future<void> refreshAll() async {
    if (kIsWeb) return;

    final userId = _userId;

    if (!NotificationService.enabled) {
      await cancelForUser(userId);
      return;
    }

    final language = await _getLanguage();
    final db = await DatabaseHelper.instance.database;
    final prefs = await SharedPreferences.getInstance();

    final rows = await db.rawQuery('''
      SELECT
        m.id AS medicament_id,
        m.nom AS medicament_nom,
        m.stock_actuel,
        p.date_heure,
        t.quantite_par_prise
      FROM prise_planifiee p
      INNER JOIN traitement t
        ON t.id = p.traitement_id
      INNER JOIN medicament m
        ON m.id = t.medicament_id
      WHERE
        p.user_id = ?
        AND t.user_id = ?
        AND m.user_id = ?
        AND p.is_deleted = 0
        AND t.is_deleted = 0
        AND m.is_deleted = 0
        AND t.actif = 1
        AND p.statut = 'planifiee'
        AND p.date_heure >= ?
      ORDER BY p.date_heure ASC
    ''', [
      userId,
      userId,
      userId,
      DateTime.now().toIso8601String(),
    ]);

    final grouped = <int, List<_DoseEvent>>{};
    final names = <int, String>{};
    final stocks = <int, double>{};

    for (final row in rows) {
      final medicamentId =
          (row['medicament_id'] as num?)?.toInt();

      final date = DateTime.tryParse(
        row['date_heure']?.toString() ?? '',
      );

      final quantity =
          (row['quantite_par_prise'] as num?)?.toDouble();

      final stock =
          (row['stock_actuel'] as num?)?.toDouble();

      if (medicamentId == null ||
          date == null ||
          quantity == null ||
          stock == null ||
          !quantity.isFinite ||
          quantity <= 0 ||
          !stock.isFinite) {
        continue;
      }

      grouped.putIfAbsent(medicamentId, () => []);
      grouped[medicamentId]!.add(_DoseEvent(date, quantity));

      names[medicamentId] = row['medicament_nom'].toString();
      stocks[medicamentId] = stock;
    }

    final pending =
        await NotificationService.notifications
            .pendingNotificationRequests();

    final pendingById = {
      for (final notification in pending)
        notification.id: notification,
    };

    final activeIds = grouped.keys
        .map(_notificationId)
        .toSet();

    // إلغاء تنبيهات المخزون التابعة لهذا الحساب فقط.
    for (final notification in pending) {
      if (_belongsToUser(notification.payload, userId) &&
          !activeIds.contains(notification.id)) {
        await NotificationService.notifications.cancel(
          id: notification.id,
        );
      }
    }

    for (final entry in grouped.entries) {
      final medicamentId = entry.key;
      final events = entry.value;

      events.sort((a, b) => a.date.compareTo(b.date));

      final stock = stocks[medicamentId] ?? 0;
      final alertDate = _calculateAlertDate(stock, events);

      final id = _notificationId(medicamentId);
      final preferenceKey =
          _preferenceKey(userId, medicamentId);

      if (alertDate == null) {
        await NotificationService.notifications.cancel(id: id);
        await prefs.remove(preferenceKey);
        continue;
      }

      final fingerprint =
          '${alertDate.toIso8601String()}|$language';

      final previousFingerprint =
          prefs.getString(preferenceKey);

      final existing = pendingById[id];
      final expectedPayload =
          _payloadForMedication(userId, medicamentId);

      if (previousFingerprint == fingerprint &&
          existing != null &&
          existing.payload == expectedPayload) {
        continue;
      }

      if (previousFingerprint == fingerprint &&
          existing == null &&
          !alertDate.isAfter(DateTime.now())) {
        continue;
      }

      await NotificationService.notifications.cancel(id: id);

      var scheduledDate = alertDate;

      if (!scheduledDate.isAfter(DateTime.now())) {
        scheduledDate = DateTime.now().add(
          const Duration(minutes: 1),
        );
      }

      final scheduledTime = tz.TZDateTime.from(
        scheduledDate,
        tz.local,
      );

      final title = _translate(
        language,
        ar: 'مخزون الدواء منخفض',
        fr: 'Stock de médicament faible',
        en: 'Low medication stock',
      );

      final body = _translate(
        language,
        ar: 'تبقى من دواء ${names[medicamentId]} كمية تكفي حوالي 5 أيام. يُرجى تجديد المخزون قبل نفاده.',
        fr: 'Il reste environ 5 jours de stock pour ${names[medicamentId]}. Veuillez renouveler le stock avant son épuisement.',
        en: 'There are about 5 days of ${names[medicamentId]} remaining. Please replenish the stock before it runs out.',
      );

      Future<void> schedule(AndroidScheduleMode mode) async {
        await NotificationService.notifications.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: scheduledTime,
          notificationDetails: _notificationDetails(language),
          androidScheduleMode: mode,
          payload: expectedPayload,
        );
      }

      try {
        await schedule(AndroidScheduleMode.exactAllowWhileIdle);
      } catch (_) {
        await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
      }

      await prefs.setString(preferenceKey, fingerprint);
    }
  }

  static DateTime? _calculateAlertDate(
    double stock,
    List<_DoseEvent> events,
  ) {
    if (events.isEmpty || stock < 0) return null;

    final now = DateTime.now();
    final fiveDaysLater = now.add(const Duration(days: 5));

    final consumptionNow = events
        .where(
          (event) =>
              !event.date.isBefore(now) &&
              event.date.isBefore(fiveDaysLater),
        )
        .fold<double>(
          0,
          (total, event) => total + event.quantity,
        );

    if (consumptionNow > 0 && stock <= consumptionNow) {
      return now;
    }

    var remainingStock = stock;

    for (var i = 0; i < events.length; i++) {
      final currentEvent = events[i];

      final windowEnd = currentEvent.date.add(
        const Duration(days: 5),
      );

      double requiredStock = 0;

      for (var j = i; j < events.length; j++) {
        if (events[j].date.isBefore(windowEnd)) {
          requiredStock += events[j].quantity;
        } else {
          break;
        }
      }

      if (requiredStock > 0 &&
          remainingStock <= requiredStock) {
        return currentEvent.date;
      }

      remainingStock -= currentEvent.quantity;

      if (remainingStock < 0) {
        return currentEvent.date;
      }
    }

    return null;
  }

  /// إلغاء تنبيهات حساب محدد فقط.
  static Future<void> cancelForUser(String userId) async {
    final pending =
        await NotificationService.notifications
            .pendingNotificationRequests();

    for (final notification in pending) {
      if (_belongsToUser(notification.payload, userId) ||
          notification.payload == '$_testPayloadPrefix$userId') {
        await NotificationService.notifications.cancel(
          id: notification.id,
        );
      }
    }

    final prefs = await SharedPreferences.getInstance();

    final prefix = '$_preferencePrefix${userId}_';

    final keys = prefs.getKeys()
        .where((key) => key.startsWith(prefix))
        .toList();

    for (final key in keys) {
      await prefs.remove(key);
    }
  }

  /// إلغاء تنبيهات الحساب الحالي فقط.
  static Future<void> cancelAll() async {
    await cancelForUser(_userId);
  }
}

class _DoseEvent {
  final DateTime date;
  final double quantity;

  const _DoseEvent(this.date, this.quantity);
}
