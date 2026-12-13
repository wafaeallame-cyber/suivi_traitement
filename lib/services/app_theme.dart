import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final ValueNotifier<ThemeMode> appThemeMode = ValueNotifier(ThemeMode.system);

ThemeData buildAppTheme(Brightness brightness) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF26766A),
    brightness: brightness,
  );
  final isLight = brightness == Brightness.light;
  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: colorScheme.outlineVariant),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    visualDensity: VisualDensity.standard,
    fontFamily: 'Roboto',
    scaffoldBackgroundColor: isLight
        ? const Color(0xFFF3F7F5)
        : colorScheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: isLight ? const Color(0xFFF3F7F5) : colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      elevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
    ),
    textTheme: ThemeData(brightness: brightness).textTheme.apply(
      fontFamily: 'Roboto',
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      color: colorScheme.surface,
    ),
    dialogTheme: DialogThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: colorScheme.surface,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isLight ? Colors.white : colorScheme.surfaceContainerHighest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: isLight ? Colors.white : colorScheme.surface,
      indicatorColor: colorScheme.secondaryContainer,
      elevation: 0,
      height: 72,
    ),
    dividerTheme: DividerThemeData(
      color: colorScheme.outlineVariant.withValues(alpha: 0.55),
      thickness: 1,
    ),
  );
}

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
