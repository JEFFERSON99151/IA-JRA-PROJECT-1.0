import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';

class JRADevelopmentPage extends StatefulWidget {
  const JRADevelopmentPage({super.key});

  @override
  State<JRADevelopmentPage> createState() => _JRADevelopmentPageState();
}

class _JRADevelopmentPageState extends State<JRADevelopmentPage> {
  static const _storageKey = 'jra_dev_workspace_v1';
  final _nameController = TextEditingController(text: 'Meu primeiro projeto');
  final _codeController = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  String _status = 'Carregando espaço de trabalho...';

  @override
  void initState() {
    super.initState();
    _loadDraft();
  }

  Future<void> _loadDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _nameController.text = prefs.getString('${_storageKey}_name') ?? 'Meu primeiro projeto';
        _codeController.text = prefs.getString(_storageKey) ??
            '// Bem-vindo ao JRA Development Studio\\n'
            '// Escreva suas ideias e organize seus trechos de código aqui.\\n';
        _loading = false;
        _status = 'Rascunho local disponível neste dispositivo.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _status = 'Armazenamento indisponível. Você ainda pode editar, mas não salvar.';
      });
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _status = 'Salvando...';
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('${_storageKey}_name', _nameController.text.trim());
      await prefs.setString(_storageKey, _codeController.text);
      if (!mounted) return;
      setState(() => _status = 'Salvo neste dispositivo.');
    } catch (_) {
      if (!mounted) return;
      setState(() => _status = 'Não foi possível salvar. Tente novamente.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('JRA DEVELOPMENT')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(18),
              children: [
                const Text('WORKSPACE LOCAL', style: TextStyle(
                  color: AppTheme.accent, letterSpacing: 2, fontWeight: FontWeight.bold,
                )),
                const SizedBox(height: 14),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Nome do projeto', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 14),
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: TextField(
                    controller: _codeController,
                    minLines: 16,
                    maxLines: 28,
                    keyboardType: TextInputType.multiline,
                    autocorrect: false,
                    enableSuggestions: false,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 13, height: 1.5),
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.all(16),
                      hintText: 'Escreva seu código ou suas anotações...',
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(_saving ? 'Salvando...' : 'Salvar rascunho'),
                ),
                const SizedBox(height: 10),
                Text(_status, textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white54, fontSize: 12)),
                const SizedBox(height: 8),
                const Text(
                  'Os rascunhos ficam no armazenamento privado do aplicativo. Este módulo ainda não compila nem executa código.',
                  style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.5),
                ),
              ],
            ),
    );
  }
}
