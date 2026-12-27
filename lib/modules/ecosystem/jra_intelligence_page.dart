import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';

class JRAIntelligencePage extends StatefulWidget {
  const JRAIntelligencePage({super.key});

  @override
  State<JRAIntelligencePage> createState() => _JRAIntelligencePageState();
}

class _JRAIntelligencePageState extends State<JRAIntelligencePage> {
  static const _key = 'jra_knowledge_items_v1';
  final _title = TextEditingController();
  final _body = TextEditingController();
  List<String> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() { _items = prefs.getStringList(_key) ?? []; _loading = false; });
  }

  Future<void> _add() async {
    final title = _title.text.trim();
    final body = _body.text.trim();
    if (title.isEmpty || body.isEmpty) return;
    final item = '$title\n$body';
    final next = [item, ..._items];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, next);
    if (!mounted) return;
    setState(() { _items = next; _title.clear(); _body.clear(); });
    Navigator.pop(context);
  }

  Future<void> _remove(int index) async {
    final next = [..._items]..removeAt(index);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, next);
    if (mounted) setState(() => _items = next);
  }

  void _newEntry() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(18, 20, 18, MediaQuery.of(sheetContext).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('NOVA NOTA DE CONHECIMENTO', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 16),
            TextField(controller: _title, decoration: const InputDecoration(labelText: 'Título', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _body, minLines: 4, maxLines: 8, decoration: const InputDecoration(labelText: 'Conteúdo', border: OutlineInputBorder())),
            const SizedBox(height: 14),
            SizedBox(width: double.infinity, child: FilledButton(onPressed: _add, child: const Text('Guardar conhecimento'))),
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
      floatingActionButton: FloatingActionButton.extended(onPressed: _newEntry, icon: const Icon(Icons.add), label: const Text('Nova nota')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(child: Padding(padding: EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.psychology_alt_outlined, size: 54, color: AppTheme.accent), SizedBox(height: 16), Text('Sua central de conhecimento', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), SizedBox(height: 8), Text('Guarde ideias, referências e informações importantes em notas privadas no dispositivo.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, height: 1.5))])))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final parts = _items[index].split('\n');
                    final title = parts.first;
                    final content = parts.skip(1).join('\n');
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.lightbulb_outline, color: AppTheme.accent),
                        title: Text(title),
                        subtitle: Text(content, maxLines: 3, overflow: TextOverflow.ellipsis),
                        trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _remove(index)),
                      ),
                    );
                  },
                ),
    );
  }
}
