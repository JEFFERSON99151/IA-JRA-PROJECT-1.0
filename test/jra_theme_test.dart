import 'package:flutter_test/flutter_test.dart';
import 'package:ia_jra_project/core/theme/jra_theme.dart';

void main() {
  group('JRA theme engine', () {
    test('provides twelve uniquely identified presets', () {
      final themes = JRAThemeEngine.themes;
      expect(themes, hasLength(12));
      expect(themes.map((theme) => theme.id).toSet(), hasLength(12));
    });

    test('default theme is the first preset', () {
      expect(
        JRAThemeEngine.defaultTheme.id,
        JRAThemeEngine.themes.first.id,
      );
    });

    test('every preset can build a Material theme', () {
      for (final preset in JRAThemeEngine.themes) {
        final theme = preset.theme;
        expect(theme.colorScheme.primary, isNotNull);
        expect(theme.brightness, preset.brightness);
      }
    });

    test('lookup returns the requested theme', () {
      for (final preset in JRAThemeEngine.themes) {
        expect(JRAThemeEngine.byId(preset.id), same(preset));
      }
    });
  });
}
