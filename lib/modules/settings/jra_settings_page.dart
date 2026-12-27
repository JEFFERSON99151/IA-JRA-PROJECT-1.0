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

  Future<void> _refresh(Future<void> Function() action) async {
    await action();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final selectedProfile = ready ? sound.profile : 'cyberpunk_hud';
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
            subtitle: Text('Cinco perfis locais com efeitos discretos'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: DropdownButtonFormField<String>(
              value: selectedProfile,
              decoration: const InputDecoration(
                labelText: 'Perfil sonoro',
                border: OutlineInputBorder(),
              ),
              items: JRASoundService.profiles.entries.map((entry) {
                return DropdownMenuItem<String>(
                  value: entry.key,
                  child: Text(entry.value),
                );
              }).toList(),
              onChanged: !ready ? null : (value) async {
                if (value == null) return;
                await sound.setProfile(value);
                if (mounted) setState(() {});
                sound.click();
              },
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.volume_up_outlined),
            title: const Text('Efeitos sonoros'),
            subtitle: const Text('Ativa ou desativa os sons da interface'),
            value: ready && sound.enabled,
            onChanged: !ready ? null : (value) async {
              await sound.setEnabled(value);
              if (mounted) setState(() {});
              if (value) sound.click();
            },
          ),
          ListTile(
            leading: const Icon(Icons.touch_app_outlined),
            title: const Text('Volume da interface'),
            subtitle: Slider(
              value: ready ? sound.uiVolume : 0.22,
              min: 0,
              max: 1,
              divisions: 20,
              label: '${((ready ? sound.uiVolume : 0.22) * 100).round()}%',
              onChanged: !ready ? null : (value) {
                sound.setUiVolume(value);
                setState(() {});
              },
              onChangeEnd: (_) => sound.click(),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_active_outlined),
            title: const Text('Volume de alertas'),
            subtitle: Slider(
              value: ready ? sound.alertVolume : 0.28,
              min: 0,
              max: 1,
              divisions: 20,
              label: '${((ready ? sound.alertVolume : 0.28) * 100).round()}%',
              onChanged: !ready ? null : (value) {
                sound.setAlertVolume(value);
                setState(() {});
              },
              onChangeEnd: (_) => sound.notification(),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.vibration),
            title: const Text('Resposta háptica'),
            subtitle: const Text('Vibração leve sincronizada com interações'),
            value: ready && sound.hapticsEnabled,
            onChanged: !ready ? null : (value) =>
                _refresh(() => sound.setHapticsEnabled(value)),
          ),
          ListTile(
            leading: const Icon(Icons.play_circle_outline),
            title: const Text('Testar perfil'),
            subtitle: const Text('Reproduz a prévia do perfil selecionado'),
            trailing: const Icon(Icons.chevron_right),
            onTap: ready ? () => sound.click() : null,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.security),
            title: const Text('Segurança'),
            subtitle: const Text('Cofre protegido por autenticação do dispositivo'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pushNamed(context, '/security'),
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
