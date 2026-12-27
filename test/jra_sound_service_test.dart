import 'package:flutter_test/flutter_test.dart';
import 'package:ia_jra_project/core/audio/jra_sound_service.dart';

void main() {
  group('JRASoundService', () {
    test('mantém os cinco perfis sonoros disponíveis', () {
      expect(JRASoundService.profiles, hasLength(5));
      expect(JRASoundService.profiles.keys, contains('cyberpunk_hud'));
      expect(JRASoundService.profiles.keys, contains('minimalist_glass'));
      expect(JRASoundService.profiles.keys, contains('deep_space'));
      expect(JRASoundService.profiles.keys, contains('retro_terminal'));
      expect(JRASoundService.profiles.keys, contains('silent'));
    });

    test('todos os perfis possuem um nome legível', () {
      expect(
        JRASoundService.profiles.values.every((name) => name.trim().isNotEmpty),
        isTrue,
      );
    });
  });
}
