import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/storage/jra_local_database.dart';
import '../../core/theme/app_theme.dart';

class JRAIntelligencePage extends StatefulWidget {
  const JRAIntelligencePage({super.key});

  @override
  State<JRAIntelligencePage> createState() => _JRAIntelligencePageState();
}

class _JRAIntelligencePageState extends State<JRAIntelligencePage> {
  static const _legacyKey = 'jra_knowledge_items_v1';
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _database = JRALocalDatabase.instance;
  List<Map<String, Object?>> _items = [];
  bool _loading = true;
  bool _saving = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      // One-way import: old SharedPreferences notes remain untouched as backup.
      final prefs = await SharedPreferences.getInstance();
      final legacy = prefs.getStringList(_legacyKey) ?? const <String>[];
      await _database.importLegacyKnowledgeNotes(legacy);
      final items = await _database.getKnowledgeDocuments();
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
        _loadError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'Não foi possível acessar o armazenamento local.';
      });
    }
  }

  Future<void> _add() async {
    if (_saving) return;
    final title = _title.text.trim();
    final body = _body.text.trim();
    if (title.isEmpty || body.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha o título e o conteúdo da nota.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await _database.saveKnowledgeDocument(
        title: title,
        sourceName: 'local_note',
        mimeType: 'text/plain',
        extractedText: body,
      );
      final items = await _database.getKnowledgeDocuments();
      if (!mounted) return;
      setState(() {
        _items = items;
        _title.clear();
        _body.clear();
        _saving = false;
      });
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Falha ao guardar a nota. Tente novamente.')),
      );
    }
  }

  Future<void> _remove(int id) async {
    try {
      await _database.deleteKnowledgeDocument(id);
      final items = await _database.getKnowledgeDocuments();
      if (mounted) setState(() => _items = items);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível remover a nota.')),
      );
    }
  }

  void _newEntry() {
    _title.clear();
    _body.clear();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          18, 20, 18, MediaQuery.of(sheetContext).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('NOVA NOTA DE CONHECIMENTO',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 16),
            TextField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Título', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _body,
              minLines: 4,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Conteúdo', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving ? null : _add,
                child: Text(_saving ? 'Guardando...' : 'Guardar conhecimento'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('JRA INTELLIGENCE')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loading ? null : _newEntry,
        icon: const Icon(Icons.add),
        label: const Text('Nova nota'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.storage_outlined, size: 48, color: AppTheme.accent),
                        const SizedBox(height: 12),
                        Text(_loadError!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () {
                            setState(() => _loading = true);
                            _load();
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Tentar novamente'),
                        ),
                      ],
                    ),
                  ),
                )
              : _items.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.psychology_alt_outlined, size: 54, color: AppTheme.accent),
                            SizedBox(height: 16),
                            Text('Sua central de conhecimento',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            SizedBox(height: 8),
                            Text(
                              'Guarde ideias, referências e informações importantes em notas privadas no dispositivo.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white54, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        final id = item['id'] as int;
                        final title = item['title'] as String? ?? 'Sem título';
                        final content = item['extracted_text'] as String? ?? '';
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.lightbulb_outline, color: AppTheme.accent),
                            title: Text(title),
                            subtitle: Text(content, maxLines: 3, overflow: TextOverflow.ellipsis),
                            trailing: IconButton(
                              tooltip: 'Remover nota',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _remove(id),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}
