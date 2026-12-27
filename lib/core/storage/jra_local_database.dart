import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Persistent local data layer. SharedPreferences remains responsible for
/// lightweight UI preferences; conversations and indexed content live here.
class JRALocalDatabase {
  JRALocalDatabase._();
  static final JRALocalDatabase instance = JRALocalDatabase._();

  static const _databaseName = 'ia_jra_local.db';
  static const _databaseVersion = 1;
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final root = await getDatabasesPath();
    final db = await openDatabase(
      p.join(root, _databaseName),
      version: _databaseVersion,
      onCreate: _createSchema,
      onUpgrade: _upgradeSchema,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
        await db.execute('PRAGMA journal_mode = WAL');
      },
    );
    _database = db;
    return db;
  }

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE chat_messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        conversation_id TEXT NOT NULL,
        role TEXT NOT NULL CHECK(role IN ('user','assistant','system')),
        content TEXT NOT NULL,
        model TEXT,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE INDEX idx_chat_conversation_time
      ON chat_messages(conversation_id, created_at)
    ''');
    await db.execute('''
      CREATE TABLE prompt_profiles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        system_prompt TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 0,
        updated_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE ops_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        level TEXT NOT NULL,
        event TEXT NOT NULL,
        details TEXT NOT NULL DEFAULT '',
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE knowledge_documents (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        source_name TEXT NOT NULL,
        mime_type TEXT NOT NULL,
        extracted_text TEXT NOT NULL,
        content_hash TEXT,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE INDEX idx_knowledge_title ON knowledge_documents(title)
    ''');
  }

  Future<void> _upgradeSchema(Database db, int oldVersion, int newVersion) async {
    // Future schema changes must be additive and versioned here.
  }

  int _now() => DateTime.now().millisecondsSinceEpoch;

  Future<int> saveMessage({
    required String conversationId,
    required String role,
    required String content,
    String? model,
  }) async {
    if (!const {'user', 'assistant', 'system'}.contains(role)) {
      throw ArgumentError.value(role, 'role', 'Unsupported message role');
    }
    final db = await database;
    return db.insert('chat_messages', {
      'conversation_id': conversationId,
      'role': role,
      'content': content,
      'model': model,
      'created_at': _now(),
    });
  }

  Future<String?> getLatestConversationId() async {
    final db = await database;
    final rows = await db.query(
      'chat_messages',
      columns: ['conversation_id'],
      orderBy: 'created_at DESC, id DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['conversation_id'] as String?;
  }

  Future<List<Map<String, Object?>>> getMessages(
    String conversationId, {
    int limit = 500,
  }) async {
    final db = await database;
    return db.query(
      'chat_messages',
      where: 'conversation_id = ?',
      whereArgs: [conversationId],
      orderBy: 'created_at ASC, id ASC',
      limit: limit.clamp(1, 2000).toInt(),
    );
  }

  Future<int> savePrompt({
    required String name,
    required String systemPrompt,
    String description = '',
    bool active = false,
  }) async {
    final db = await database;
    return db.insert('prompt_profiles', {
      'name': name.trim(),
      'description': description.trim(),
      'system_prompt': systemPrompt,
      'is_active': active ? 1 : 0,
      'updated_at': _now(),
    });
  }

  Future<List<Map<String, Object?>>> getPrompts() async {
    final db = await database;
    return db.query('prompt_profiles', orderBy: 'updated_at DESC, id DESC');
  }

  Future<void> activatePrompt(int id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update('prompt_profiles', {'is_active': 0});
      await txn.update(
        'prompt_profiles',
        {'is_active': 1, 'updated_at': _now()},
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  Future<int> addOpsLog({
    required String level,
    required String event,
    String details = '',
  }) async {
    final db = await database;
    return db.insert('ops_logs', {
      'level': level,
      'event': event,
      'details': details,
      'created_at': _now(),
    });
  }

  Future<List<Map<String, Object?>>> recentOpsLogs({int limit = 100}) async {
    final db = await database;
    return db.query(
      'ops_logs',
      orderBy: 'created_at DESC, id DESC',
      limit: limit.clamp(1, 1000).toInt(),
    );
  }

  Future<int> saveKnowledgeDocument({
    required String title,
    required String sourceName,
    required String mimeType,
    required String extractedText,
    String? contentHash,
  }) async {
    final db = await database;
    return db.insert('knowledge_documents', {
      'title': title,
      'source_name': sourceName,
      'mime_type': mimeType,
      'extracted_text': extractedText,
      'content_hash': contentHash,
      'created_at': _now(),
    });
  }

  /// Simple local lexical retrieval. Embedding/vector search can be added
  /// later without changing the document storage contract.
  Future<List<Map<String, Object?>>> searchKnowledge(
    String query, {
    int limit = 8,
  }) async {
    final terms = query
        .trim()
        .split(RegExp(r'\s+'))
        .where((term) => term.length >= 2)
        .take(8)
        .toList();
    if (terms.isEmpty) return [];
    final where = terms.map((_) => 'extracted_text LIKE ?').join(' OR ');
    final args = terms.map((term) => '%$term%').toList();
    final db = await database;
    return db.query(
      'knowledge_documents',
      columns: ['id', 'title', 'source_name', 'mime_type', 'extracted_text', 'created_at'],
      where: where,
      whereArgs: args,
      orderBy: 'created_at DESC',
      limit: limit.clamp(1, 20).toInt(),
    );
  }

  Future<void> importLegacyKnowledgeNotes(List<String> notes) async {
    if (notes.isEmpty) return;
    final db = await database;
    await db.transaction((txn) async {
      for (final note in notes) {
        final parts = note.split('\n');
        final title = parts.isEmpty ? 'Nota importada' : parts.first.trim();
        final body = parts.skip(1).join('\n').trim();
        if (title.isEmpty || body.isEmpty) continue;
        final existing = await txn.query(
          'knowledge_documents',
          columns: ['id'],
          where: 'source_name = ? AND title = ? AND extracted_text = ?',
          whereArgs: ['legacy_shared_preferences', title, body],
          limit: 1,
        );
        if (existing.isNotEmpty) continue;
        await txn.insert('knowledge_documents', {
          'title': title,
          'source_name': 'legacy_shared_preferences',
          'mime_type': 'text/plain',
          'extracted_text': body,
          'created_at': _now(),
        });
      }
    });
  }

  Future<List<Map<String, Object?>>> getKnowledgeDocuments() async {
    final db = await database;
    return db.query(
      'knowledge_documents',
      columns: ['id', 'title', 'source_name', 'mime_type', 'extracted_text', 'created_at'],
      orderBy: 'created_at DESC, id DESC',
    );
  }

  Future<int> deleteKnowledgeDocument(int id) async {
    final db = await database;
    return db.delete(
      'knowledge_documents',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
