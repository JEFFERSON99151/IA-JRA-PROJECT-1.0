import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const background = Color(0xFF080A0F);
  static const surface = Color(0xFF11151D);
  static const accent = Color(0xFF8B5CF6);

  static final dark = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.dark(
      primary: accent,
      surface: surface,
    ),
    useMaterial3: true,
    fontFamily: 'Roboto',
  );
}
