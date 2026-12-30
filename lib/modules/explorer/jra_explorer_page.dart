import 'package:material_ui/material_ui.dart';
import '../../core/audio/jra_sound_service.dart';

class JRAExplorerPage extends StatelessWidget {
  const JRAExplorerPage({super.key});

  static const tools = [
    ('AI Assistant', Icons.psychology, 'Assistente inteligente'),
    ('Prompt Laboratory', Icons.science, 'Laboratório de prompts'),
    ('Knowledge Explorer', Icons.travel_explore, 'Exploração de conhecimento'),
    ('Code Studio', Icons.code, 'Ambiente de desenvolvimento'),
    ('System Diagnostics', Icons.monitor_heart, 'Diagnóstico do aplicativo'),
    ('Extensions', Icons.extension, 'Central de extensões'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('JRA EXPLORER')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'EXPLORE O ECOSSISTEMA JRA',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 18),
          for (final tool in tools)
            Card(
              child: ListTile(
                leading: Icon(tool.$2),
                title: Text(tool.$1),
                subtitle: Text(tool.$3),
                trailing: const Icon(Icons.arrow_forward_ios, size: 15),
                onTap: () {
                  JRASoundService.instance.click();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${tool.$1}: módulo em expansão')),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
