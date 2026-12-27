import 'package:flutter/material.dart';
import 'anonymous_background.dart';
import 'cyber_video_background.dart';

class JRAHomeShell extends StatelessWidget {
  final Widget child;

  const JRAHomeShell({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return CyberVideoBackground(
      child: AnonymousBackground(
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
                    onPressed: () =>
                        Navigator.pushNamed(context, '/explorer'),
                    child: const Icon(Icons.explore),
                  ),
                  const SizedBox(height: 10),
                  FloatingActionButton.small(
                    heroTag: 'jra_settings',
                    tooltip: 'Configurações',
                    onPressed: () =>
                        Navigator.pushNamed(context, '/settings'),
                    child: const Icon(Icons.settings),
                  ),
                  const SizedBox(height: 10),
                  FloatingActionButton(
                    heroTag: 'jra_themes',
                    tooltip: 'Temas',
                    onPressed: () =>
                        Navigator.pushNamed(context, '/themes'),
                    child: const Icon(Icons.palette),
                  ),
                ],
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}
