import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notification_service.dart';

final ValueNotifier<Locale> appLocale =
    ValueNotifier(const Locale('fr'));

Future<void> changerLangue(String langue) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('language', langue);

  appLocale.value = Locale(langue);

  await NotificationService.refreshReminders(
    forceReschedule: true,
  );
}