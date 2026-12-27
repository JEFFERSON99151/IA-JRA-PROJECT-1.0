import 'package:flutter/material.dart';
import '../../core/security/jra_secure_vault.dart';

class JRASecurityPage extends StatefulWidget {
  const JRASecurityPage({super.key});

  @override
  State<JRASecurityPage> createState() => _JRASecurityPageState();
}

class _JRASecurityPageState extends State<JRASecurityPage> {
  static const _keys = <String, String>{
    'GROQ_API_KEY': 'Groq API key',
    'GEMINI_API_KEY': 'Gemini API key',
    'OPENROUTER_API_KEY': 'OpenRouter API key',
    'GITHUB_TOKEN': 'GitHub personal token',
    'JRA_API_BASE_URL': 'Render backend URL',
    'SUPABASE_PUBLISHABLE_KEY': 'Supabase publishable key',
  };

  final _vault = JRASecureVault.instance;
  final _secret = TextEditingController();
  String _selectedKey = 'GROQ_API_KEY';
  bool _busy = false;
  bool _reveal = false;
  String? _status;

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      await action();
    } catch (_) {
      if (mounted) setState(() => _status = 'Não foi possível concluir a operação segura.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() => _run(() async {
    final value = _secret.text.trim();
    if (value.isEmpty) {
      setState(() => _status = 'Informe o valor da credencial.');
      return;
    }
    final saved = await _vault.writeSecret(key: _selectedKey, value: value);
    if (!mounted) return;
    setState(() {
      _status = saved
          ? 'Credencial armazenada no cofre protegido do Android.'
          : 'Autenticação cancelada ou indisponível.';
      if (saved) _secret.clear();
    });
  });

  Future<void> _read() => _run(() async {
    final value = await _vault.readSecret(_selectedKey);
    if (!mounted) return;
    setState(() {
      if (value == null) {
        _status = 'Credencial não encontrada ou acesso não autorizado.';
      } else {
        _secret.text = value;
        _status = 'Credencial carregada após autenticação local.';
      }
    });
  });

  Future<void> _delete() => _run(() async {
    final deleted = await _vault.deleteSecret(_selectedKey);
    if (!mounted) return;
    setState(() {
      _status = deleted
          ? 'Credencial removida do cofre.'
          : 'Autenticação cancelada ou credencial não removida.';
      if (deleted) _secret.clear();
    });
  });

  @override
  void dispose() {
    _secret.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('JRA SECURITY VAULT')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Icon(Icons.shield_moon_outlined, size: 48),
          const SizedBox(height: 12),
          const Text(
            'Cofre local protegido',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'As credenciais ficam no armazenamento criptografado do Android. '
            'Cada leitura, gravação ou remoção exige autenticação do dispositivo. '
            'Nunca use uma chave service_role do Supabase neste aplicativo.',
            style: TextStyle(color: Colors.white60, height: 1.5),
          ),
          const SizedBox(height: 22),
          DropdownButtonFormField<String>(
            value: _selectedKey,
            decoration: const InputDecoration(
              labelText: 'Credencial',
              border: OutlineInputBorder(),
            ),
            items: _keys.entries.map((entry) => DropdownMenuItem(
              value: entry.key,
              child: Text(entry.value),
            )).toList(),
            onChanged: _busy ? null : (value) {
              if (value == null) return;
              setState(() {
                _selectedKey = value;
                _secret.clear();
                _status = null;
              });
            },
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _secret,
            obscureText: !_reveal,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: 'Valor secreto',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: _reveal ? 'Ocultar' : 'Mostrar',
                onPressed: () => setState(() => _reveal = !_reveal),
                icon: Icon(_reveal ? Icons.visibility_off : Icons.visibility),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _busy ? null : _save,
            icon: const Icon(Icons.lock_outline),
            label: const Text('Salvar no cofre'),
          ),
          OutlinedButton.icon(
            onPressed: _busy ? null : _read,
            icon: const Icon(Icons.key_outlined),
            label: const Text('Ler credencial protegida'),
          ),
          TextButton.icon(
            onPressed: _busy ? null : _delete,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Remover credencial'),
          ),
          if (_busy) const Center(child: Padding(
            padding: EdgeInsets.all(12),
            child: CircularProgressIndicator(),
          )),
          if (_status != null) Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(_status!, style: const TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }
}
