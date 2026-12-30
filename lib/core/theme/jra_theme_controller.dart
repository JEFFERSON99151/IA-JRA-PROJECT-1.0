import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'jra_theme.dart';

class JRAThemeController extends ChangeNotifier {
  static const _key = 'jra_selected_theme';

  JRAThemePreset _current = JRAThemeEngine.defaultTheme;

  JRAThemePreset get current => _current;
  ThemeData get theme => _current.theme;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);

    if (saved != null) {
      for (final item in JRAThemeEngine.themes) {
        if (item.id.name == saved) {
          _current = item;
          break;
        }
      }
    }
    notifyListeners();
  }

  Future<void> selectTheme(JRAThemeId id) async {
    _current = JRAThemeEngine.byId(id);
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, id.name);
  }
}
