import 'package:flutter_test/flutter_test.dart';
import 'package:ia_jra_project/core/theme/jra_theme.dart';

void main() {
  group('JRAThemeEngine', () {
    test('contains unique theme identifiers', () {
      final ids = JRAThemeEngine.themes.map((theme) => theme.id).toSet();
      expect(ids.length, JRAThemeEngine.themes.length);
    });

    test('every preset can produce a Flutter ThemeData', () {
      for (final preset in JRAThemeEngine.themes) {
        expect(preset.name.trim(), isNotEmpty);
        expect(preset.theme.colorScheme.primary, isA<Color>());
      }
    });

    test('default theme is the first registered preset', () {
      expect(JRAThemeEngine.defaultTheme.id, JRAThemeEngine.themes.first.id);
    });
  });
}
