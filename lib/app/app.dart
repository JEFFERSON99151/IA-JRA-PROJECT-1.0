import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../modules/home/home_page.dart';

class JRAApp extends StatelessWidget {
  const JRAApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'IA JRA PROJECT 1.0',
      theme: AppTheme.dark,
      home: const HomePage(),
    );
  }
}
