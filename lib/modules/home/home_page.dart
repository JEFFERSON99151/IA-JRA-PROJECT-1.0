import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        title: const Text(
          'IA JRA',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 18),
            child: Icon(Icons.memory, color: AppTheme.accent),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 25),
            const Text(
              'PROJECT 1.0',
              style: TextStyle(
                color: AppTheme.accent,
                letterSpacing: 4,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'O futuro começa aqui.',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              'Seu ambiente pessoal de inteligência e tecnologia.',
              style: TextStyle(color: Colors.grey.shade500),
            ),
            const SizedBox(height: 35),
            _panel(
              icon: Icons.auto_awesome,
              title: 'JRA ASSISTANT',
              subtitle: 'Módulo reservado para sua futura IA.',
            ),
            const SizedBox(height: 15),
            _panel(
              icon: Icons.extension,
              title: 'SYSTEM MODULES',
              subtitle: 'Espaço para futuras expansões.',
            ),
            const SizedBox(height: 15),
            _panel(
              icon: Icons.settings_outlined,
              title: 'SYSTEM SETTINGS',
              subtitle: 'Personalização do ambiente.',
            ),
            const Spacer(),
            Center(
              child: Text(
                'IA JRA PROJECT 1.0  •  INITIAL BUILD',
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 10,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  Widget _panel({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.accent, size: 27),
          const SizedBox(width: 17),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
