import 'package:material_ui/material_ui.dart';
import '../theme/jra_theme.dart';
import '../audio/jra_sound_service.dart';
import 'cyber_video_background.dart';

class JRAHomeShell extends StatelessWidget {
  final Widget child;
  final JRAThemeId themeId;

  const JRAHomeShell({
    super.key,
    required this.child,
    required this.themeId,
  });

  @override
  Widget build(BuildContext context) {
    return CyberVideoBackground(
      themeId: themeId,
      child: Stack(
        fit: StackFit.expand,
        children: [
          child,
          Positioned(
            right: 16,
            bottom: 18,
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FloatingActionButton.small(
                    heroTag: 'jra_explorer',
                    tooltip: 'Explorar',
                    onPressed: () { JRASoundService.instance.navigation(); Navigator.pushNamed(context, '/explorer'); },
                    child: const Icon(Icons.explore),
                  ),
                  const SizedBox(height: 10),
                  FloatingActionButton.small(
                    heroTag: 'jra_settings',
                    tooltip: 'Configurações',
                    onPressed: () { JRASoundService.instance.navigation(); Navigator.pushNamed(context, '/settings'); },
                    child: const Icon(Icons.settings),
                  ),
                  const SizedBox(height: 10),
                  FloatingActionButton(
                    heroTag: 'jra_themes',
                    tooltip: 'Temas',
                    onPressed: () { JRASoundService.instance.navigation(); Navigator.pushNamed(context, '/themes'); },
                    child: const Icon(Icons.palette),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
