import 'package:flutter/material.dart';

import '../core/theme/jra_theme_controller.dart';
import '../core/audio/jra_sound_service.dart';
import '../core/visual/jra_home_shell.dart';
import '../modules/home/home_page.dart';
import '../modules/themes/theme_center_page.dart';
import '../modules/explorer/jra_explorer_page.dart';
import '../modules/settings/jra_settings_page.dart';
import '../modules/security/jra_security_page.dart';

class JRAApp extends StatefulWidget {
  const JRAApp({super.key});

  @override
  State<JRAApp> createState() => _JRAAppState();
}

class _JRAAppState extends State<JRAApp> {
  late final JRAThemeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = JRAThemeController();
    _controller.initialize();
    JRASoundService.instance.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'IA JRA PROJECT',
          theme: _controller.theme,
          home: JRAHomeShell(
            themeId: _controller.current.id,
            child: const HomePage(),
          ),
          routes: {
            '/themes': (_) =>
                JRAThemeCenterPage(controller: _controller),
            '/explorer': (_) => const JRAExplorerPage(),
            '/settings': (_) => const JRASettingsPage(),
            '/security': (_) => const JRASecurityPage(),
          },
        );
      },
    );
  }
}
