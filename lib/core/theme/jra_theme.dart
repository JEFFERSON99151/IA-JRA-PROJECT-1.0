import 'package:flutter/material.dart';

enum JRAThemeId {
  anonymous,
  blood,
  purple,
  matrix,
  cyberBlue,
  light,
  titanium,
  crimson,
  emerald,
  amoled,
  arctic,
  sunset,
  paraNicolly,
}

class JRAThemePreset {
  final JRAThemeId id;
  final String name;
  final String description;
  final Color primary;
  final Color background;
  final Color surface;
  final Brightness brightness;

  const JRAThemePreset({
    required this.id,
    required this.name,
    required this.description,
    required this.primary,
    required this.background,
    required this.surface,
    this.brightness = Brightness.dark,
  });

  ThemeData get theme {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
      surface: surface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      dividerColor: primary.withValues(alpha: 0.22),
    );
  }
}

class JRAThemeEngine {
  JRAThemeEngine._();

  static const List<JRAThemePreset> themes = [
    JRAThemePreset(
      id: JRAThemeId.anonymous,
      name: 'Anonymous Dark',
      description: 'Identidade principal JRA',
      primary: Color(0xFFB000FF),
      background: Color(0xFF08080D),
      surface: Color(0xFF17131F),
    ),
    JRAThemePreset(
      id: JRAThemeId.blood,
      name: 'Blood',
      description: 'Preto e vermelho',
      primary: Color(0xFFFF263F),
      background: Color(0xFF090609),
      surface: Color(0xFF211015),
    ),
    JRAThemePreset(
      id: JRAThemeId.purple,
      name: 'Purple',
      description: 'Cyber roxo',
      primary: Color(0xFFAD7AFF),
      background: Color(0xFF10091C),
      surface: Color(0xFF211633),
    ),
    JRAThemePreset(
      id: JRAThemeId.matrix,
      name: 'Matrix',
      description: 'Terminal verde',
      primary: Color(0xFF39FF88),
      background: Color(0xFF030D08),
      surface: Color(0xFF102219),
    ),
    JRAThemePreset(
      id: JRAThemeId.cyberBlue,
      name: 'Cyber Blue',
      description: 'Tecnologia azul',
      primary: Color(0xFF28BFFF),
      background: Color(0xFF06101B),
      surface: Color(0xFF102438),
    ),
    JRAThemePreset(
      id: JRAThemeId.light,
      name: 'Light',
      description: 'Minimalista claro',
      primary: Color(0xFF4242A8),
      background: Color(0xFFF0F1F6),
      surface: Color(0xFFFFFFFF),
      brightness: Brightness.light,
    ),
    JRAThemePreset(
      id: JRAThemeId.titanium,
      name: 'Titanium',
      description: 'Metal e grafite',
      primary: Color(0xFFB9C2D0),
      background: Color(0xFF101318),
      surface: Color(0xFF242A33),
    ),
    JRAThemePreset(
      id: JRAThemeId.crimson,
      name: 'Crimson',
      description: 'Vermelho profundo',
      primary: Color(0xFFD92355),
      background: Color(0xFF13070D),
      surface: Color(0xFF29101B),
    ),
    JRAThemePreset(
      id: JRAThemeId.emerald,
      name: 'Emerald',
      description: 'Verde esmeralda',
      primary: Color(0xFF00C995),
      background: Color(0xFF06120F),
      surface: Color(0xFF10251F),
    ),
    JRAThemePreset(
      id: JRAThemeId.amoled,
      name: 'AMOLED',
      description: 'Preto absoluto',
      primary: Color(0xFFFFFFFF),
      background: Color(0xFF000000),
      surface: Color(0xFF101010),
    ),
    JRAThemePreset(
      id: JRAThemeId.arctic,
      name: 'Arctic',
      description: 'Gelo e ciano',
      primary: Color(0xFF75E6FF),
      background: Color(0xFF07131A),
      surface: Color(0xFF142A35),
    ),
    JRAThemePreset(
      id: JRAThemeId.paraNicolly,
      name: 'PARA NICOLLY',
      description: 'Encanto do bayou · magia verde',
      primary: Color(0xFF8CFF9A),
      background: Color(0xFF061A12),
      surface: Color(0xFF103A28),
    ),
    JRAThemePreset(
      id: JRAThemeId.sunset,
      name: 'Sunset',
      description: 'Laranja e violeta',
      primary: Color(0xFFFF8A48),
      background: Color(0xFF180D19),
      surface: Color(0xFF302039),
    ),
  ];

  static JRAThemePreset get defaultTheme => themes.first;

  static JRAThemePreset byId(JRAThemeId id) {
    return themes.firstWhere((theme) => theme.id == id);
  }
}
