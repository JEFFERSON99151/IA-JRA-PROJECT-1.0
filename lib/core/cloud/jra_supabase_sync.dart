import 'package:supabase_flutter/supabase_flutter.dart';

/// Optional cloud backup. Disabled unless the app is built with a Supabase
/// project URL and publishable key. Row ownership is enforced by PostgreSQL RLS.
class JRASupabaseSync {
  JRASupabaseSync._();
  static final JRASupabaseSync instance = JRASupabaseSync._();

  static const _url = String.fromEnvironment('JRA_SUPABASE_URL');
  static const _publishableKey =
      String.fromEnvironment('JRA_SUPABASE_PUBLISHABLE_KEY');

  bool _initialized = false;
  bool _initializationAttempted = false;

  bool get isConfigured => _url.isNotEmpty && _publishableKey.isNotEmpty;
  bool get isInitialized => _initialized;

  Future<bool> initializeIfConfigured() async {
    if (_initialized) return true;
    if (_initializationAttempted || !isConfigured) return false;
    _initializationAttempted = true;
    try {
      await Supabase.initialize(url: _url, publishableKey: _publishableKey);
      _initialized = true;
      return true;
    } catch (_) {
      // Cloud sync is optional: a missing or unavailable cloud service must
      // never prevent local app startup.
      return false;
    }
  }

  SupabaseClient get _client {
    if (!_initialized) {
      throw StateError('Sincronização Supabase não está configurada.');
    }
    return Supabase.instance.client;
  }

  String _requireUserId() {
    final session = _client.auth.currentSession;
    final userId = session?.user.id;
    if (userId == null || userId.isEmpty) {
      throw StateError('Entre na sua conta para usar o backup em nuvem.');
    }
    return userId;
  }

  Future<void> uploadBackup(Map<String, Object?> backup) async {
    final userId = _requireUserId();
    await _client.from('jra_user_backups').upsert(
      {
        'user_id': userId,
        'backup': backup,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      onConflict: 'user_id',
    );
  }

  Future<Map<String, dynamic>?> downloadBackup() async {
    final userId = _requireUserId();
    final row = await _client
        .from('jra_user_backups')
        .select('backup')
        .eq('user_id', userId)
        .maybeSingle();
    final backup = row?['backup'];
    if (backup is Map<String, dynamic>) return backup;
    if (backup is Map) return Map<String, dynamic>.from(backup);
    return null;
  }

  Future<void> signOut() async {
    if (_initialized) await _client.auth.signOut();
  }
}
