import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/database_helper.dart';
import 'notification_service.dart';

class StockNotificationService {
  static const String _payload = 'stock_alert';
  static const String _preferencePrefix = 'stock_alert_date_';
  static const int _notificationIdBase = 2000000000;

  // معرف مستقل للإشعار التجريبي.
  static const int _testNotificationId = 1999999999;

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

  /// إرسال إشعار تجريبي فوري دون تغيير المخزون أو قاعدة البيانات.
  /// ترجع false إذا كانت الإشعارات غير مفعلة.
  static Future<bool> showTestNotification(
    String medicamentNom,
  ) async {
    if (!NotificationService.enabled) {
      return false;
    }

    final language = await _getLanguage();

    final details = NotificationDetails(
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
      notificationDetails: details,
      payload: 'stock_alert_test',
    );

    return true;
  }

  static Future<void> refreshAll() async {
    if (!NotificationService.enabled) {
      await cancelAll();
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
      WHERE t.actif = 1
        AND p.statut = 'planifiee'
        AND p.date_heure >= ?
      ORDER BY p.date_heure ASC
    ''', [
      DateTime.now().toIso8601String(),
    ]);

    final grouped = <int, List<_DoseEvent>>{};
    final names = <int, String>{};
    final stocks = <int, double>{};

    for (final row in rows) {
      final medicamentId =
          (row['medicament_id'] as num).toInt();

      final date = DateTime.tryParse(
        row['date_heure'].toString(),
      );

      if (date == null) continue;

      final quantity =
          (row['quantite_par_prise'] as num).toDouble();

      final stock =
          (row['stock_actuel'] as num).toDouble();

      if (!quantity.isFinite || quantity <= 0) continue;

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

    for (final notification in pending) {
      if (notification.payload == _payload &&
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
          '$_preferencePrefix$medicamentId';

      if (alertDate == null) {
        await NotificationService.notifications.cancel(id: id);
        await prefs.remove(preferenceKey);
        continue;
      }

      // تضمين اللغة في البصمة حتى يعاد جدولة الإشعار عند تغيير اللغة.
      final fingerprint =
          '${alertDate.toIso8601String()}|$language';

      final previousFingerprint = prefs.getString(preferenceKey);
      final existing = pendingById[id];

      if (previousFingerprint == fingerprint &&
          existing != null) {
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

      final details = NotificationDetails(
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
          notificationDetails: details,
          androidScheduleMode: mode,
          payload: _payload,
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

  static Future<void> cancelAll() async {
    final pending =
        await NotificationService.notifications
            .pendingNotificationRequests();

    for (final notification in pending) {
      if (notification.payload == _payload) {
        await NotificationService.notifications.cancel(
          id: notification.id,
        );
      }
    }

    final prefs = await SharedPreferences.getInstance();

    final keys = prefs.getKeys()
        .where((key) => key.startsWith(_preferencePrefix))
        .toList();

    for (final key in keys) {
      await prefs.remove(key);
    }
  }
}

class _DoseEvent {
  final DateTime date;
  final double quantity;

  const _DoseEvent(this.date, this.quantity);
}