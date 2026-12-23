import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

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
              'PROJECT 1.1',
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
              context,
              icon: Icons.auto_awesome,
              title: 'JRA ASSISTANT',
              subtitle: 'Acesse seu ambiente de inteligência.',
              page: const AssistantPage(),
            ),
            const SizedBox(height: 15),
            _panel(
              context,
              icon: Icons.extension,
              title: 'SYSTEM MODULES',
              subtitle: 'Explore os módulos do sistema.',
              page: const ModulesPage(),
            ),
            const SizedBox(height: 15),
            _panel(
              context,
              icon: Icons.settings_outlined,
              title: 'SYSTEM SETTINGS',
              subtitle: 'Informações e configurações.',
              page: const SettingsPage(),
            ),
            const Spacer(),
            Center(
              child: Text(
                'IA JRA PROJECT 1.1',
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

  Widget _panel(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget page,
  }) {
    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => _open(context, page),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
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
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white38,
                size: 15,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key});

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('JRA ASSISTANT')),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.auto_awesome,
              color: AppTheme.accent,
              size: 42,
            ),
            const SizedBox(height: 20),
            const Text(
              'Bem-vindo ao JRA Assistant.',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Esta é a interface inicial do assistente. '
              'A conexão com um modelo de inteligência artificial '
              'ainda precisa ser desenvolvida.',
              style: TextStyle(color: Colors.white60, height: 1.5),
            ),
            const Spacer(),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Digite uma mensagem...',
                filled: true,
                fillColor: AppTheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(
                    Icons.send,
                    color: AppTheme.accent,
                  ),
                  onPressed: () {
                    if (controller.text.trim().isEmpty) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Interface pronta. A IA ainda não está conectada.',
                        ),
                      ),
                    );
                    controller.clear();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ModulesPage extends StatelessWidget {
  const ModulesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SYSTEM MODULES')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: const [
          _ModuleTile(
            icon: Icons.auto_awesome,
            title: 'JRA Assistant',
            subtitle: 'Interface do assistente',
          ),
          _ModuleTile(
            icon: Icons.code,
            title: 'Development',
            subtitle: 'Espaço para ferramentas de desenvolvimento',
          ),
          _ModuleTile(
            icon: Icons.memory,
            title: 'System Core',
            subtitle: 'Área de expansão do núcleo do sistema',
          ),
          _ModuleTile(
            icon: Icons.security,
            title: 'Security',
            subtitle: 'Área reservada para ferramentas de segurança',
          ),
        ],
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _ModuleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.accent, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(
                  fontWeight: FontWeight.bold,
                )),
                const SizedBox(height: 5),
                Text(subtitle, style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SYSTEM SETTINGS')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Icon(
            Icons.settings,
            color: AppTheme.accent,
            size: 45,
          ),
          const SizedBox(height: 20),
          const Text(
            'Configurações do sistema',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 22),
          const ListTile(
            leading: Icon(Icons.palette, color: AppTheme.accent),
            title: Text('Interface'),
            subtitle: Text('Tema Dark / Roxo'),
          ),
          const Divider(color: Colors.white12),
          const ListTile(
            leading: Icon(Icons.info_outline, color: AppTheme.accent),
            title: Text('Versão'),
            subtitle: Text('IA JRA PROJECT 1.1'),
          ),
          const Divider(color: Colors.white12),
          const ListTile(
            leading: Icon(Icons.phone_android, color: AppTheme.accent),
            title: Text('Plataforma'),
            subtitle: Text('Android'),
          ),
        ],
      ),
    );
  }
}
