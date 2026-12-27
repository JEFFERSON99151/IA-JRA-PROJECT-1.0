import 'package:flutter/material.dart';
import '../../core/audio/jra_sound_service.dart';

class JRASettingsPage extends StatefulWidget {
  const JRASettingsPage({super.key});

  @override
  State<JRASettingsPage> createState() => _JRASettingsPageState();
}

class _JRASettingsPageState extends State<JRASettingsPage> {
  final sound = JRASoundService.instance;
  bool ready = false;

  @override
  void initState() {
    super.initState();
    sound.initialize().then((_) {
      if (mounted) setState(() => ready = true);
    });
  }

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
            onTap: () {
              sound.navigation();
              Navigator.pushNamed(context, '/themes');
            },
          ),
          ListTile(
            leading: const Icon(Icons.explore_outlined),
            title: const Text('Explorar módulos'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              sound.navigation();
              Navigator.pushNamed(context, '/explorer');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.widgets_outlined),
            title: const Text('Módulos do sistema'),
            subtitle: const Text('Acesse as opções e ferramentas do JRA'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              sound.navigation();
              Navigator.pushNamed(context, '/explorer');
            },
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.graphic_eq),
            title: Text('IDENTIDADE SONORA'),
            subtitle: Text('Efeitos eletrônicos discretos do JRA'),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.volume_up_outlined),
            title: const Text('Efeitos sonoros'),
            subtitle: const Text('Toques, navegação, temas e notificações'),
            value: ready && sound.enabled,
            onChanged: !ready ? null : (value) async {
              await sound.setEnabled(value);
              if (mounted) setState(() {});
              if (value) sound.click();
            },
          ),
          ListTile(
            leading: const Icon(Icons.equalizer),
            title: const Text('Intensidade dos efeitos'),
            subtitle: Slider(
              value: ready ? sound.volume : 0.22,
              min: 0,
              max: 0.45,
              divisions: 9,
              label: '${((ready ? sound.volume : 0.22) * 100).round()}%',
              onChanged: !ready ? null : (value) async {
                await sound.setVolume(value);
                if (mounted) setState(() {});
              },
              onChangeEnd: (_) => sound.click(),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.play_circle_outline),
            title: const Text('Testar som'),
            subtitle: const Text('Prévia do clique eletrônico principal'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => sound.click(),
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
