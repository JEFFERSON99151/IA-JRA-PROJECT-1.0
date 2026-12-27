import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small, local-only sound layer. Every effect is an original generated asset.
class JRASoundService {
  JRASoundService._();
  static final JRASoundService instance = JRASoundService._();

  static const _enabledKey = 'jra_sounds_enabled';
  static const _volumeKey = 'jra_sounds_volume';

  final AudioPlayer _player = AudioPlayer();
  SharedPreferences? _prefs;
  bool _enabled = true;
  double _volume = 0.22;
  bool _ready = false;

  bool get enabled => _enabled;
  double get volume => _volume;

  Future<void> initialize() async {
    if (_ready) return;
    _prefs = await SharedPreferences.getInstance();
    _enabled = _prefs?.getBool(_enabledKey) ?? true;
    _volume = (_prefs?.getDouble(_volumeKey) ?? 0.22).clamp(0.0, 0.45).toDouble();
    await _player.setReleaseMode(ReleaseMode.stop);
    _ready = true;
  }

  Future<void> setEnabled(bool value) async {
    await initialize();
    _enabled = value;
    await _prefs?.setBool(_enabledKey, value);
  }

  Future<void> setVolume(double value) async {
    await initialize();
    _volume = value.clamp(0.0, 0.45).toDouble();
    await _prefs?.setDouble(_volumeKey, _volume);
  }

  Future<void> _play(String file) async {
    await initialize();
    if (!_enabled || _volume <= 0) return;
    try {
      await _player.stop();
      await _player.setVolume(_volume);
      await _player.play(AssetSource('audio/$file'));
    } catch (_) {
      // Audio must never interrupt navigation or other app functionality.
    }
  }

  Future<void> click() => _play('ui_click.wav');
  Future<void> navigation() => _play('navigation.wav');
  Future<void> themeChange() => _play('theme_change.wav');
  Future<void> notification() => _play('notification.wav');
  Future<void> alert() => _play('alert.wav');

  Future<void> dispose() => _player.dispose();
}
