
import 'package:material_ui/material_ui.dart'
    show ThemeMode, ValueNotifier;
import 'package:shared_preferences/shared_preferences.dart';

final ValueNotifier<ThemeMode> appThemeMode =
    ValueNotifier(ThemeMode.system);

Future<void> chargerTheme() async {
  final prefs = await SharedPreferences.getInstance();
  final savedTheme = prefs.getString('theme_mode') ?? 'system';

  switch (savedTheme) {
    case 'light':
      appThemeMode.value = ThemeMode.light;
      break;
    case 'dark':
      appThemeMode.value = ThemeMode.dark;
      break;
    default:
      appThemeMode.value = ThemeMode.system;
  }
}

Future<void> changerTheme(String theme) async {
  final prefs = await SharedPreferences.getInstance();

  await prefs.setString('theme_mode', theme);

  switch (theme) {
    case 'light':
      appThemeMode.value = ThemeMode.light;
      break;
    case 'dark':
      appThemeMode.value = ThemeMode.dark;
      break;
    default:
      appThemeMode.value = ThemeMode.system;
  }
}
