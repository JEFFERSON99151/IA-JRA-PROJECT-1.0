import 'package:flutter/material.dart';

class JRASettingsPage extends StatelessWidget {
  const JRASettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('JRA SETTINGS')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ListTile(
            leading: Icon(Icons.tune),
            title: Text('Personalização'),
            subtitle: Text('Configure a identidade visual'),
          ),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Central de temas'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pushNamed(context, '/themes'),
          ),
          ListTile(
            leading: const Icon(Icons.explore_outlined),
            title: const Text('Explorar módulos'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pushNamed(context, '/explorer'),
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.security),
            title: Text('Segurança'),
            subtitle: Text('Painel de configurações em desenvolvimento'),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Sobre o JRA'),
            subtitle: Text('IA JRA PROJECT · Evolution'),
          ),
        ],
      ),
    );
  }
}
