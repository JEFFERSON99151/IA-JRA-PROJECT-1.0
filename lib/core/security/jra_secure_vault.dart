import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

/// Secrets are stored by flutter_secure_storage using Android Keystore-backed
/// encryption. Values are never copied to SharedPreferences or chat logs.
class JRASecureVault {
  JRASecureVault._();
  static final JRASecureVault instance = JRASecureVault._();

  static const _storage = FlutterSecureStorage();
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> get biometricAvailable async {
    try {
      return await _auth.isDeviceSupported() &&
          await _auth.canCheckBiometrics;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _authorize(String reason) async {
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) return false;
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> writeSecret({
    required String key,
    required String value,
  }) async {
    if (key.trim().isEmpty || value.isEmpty) {
      throw ArgumentError('A chave e o valor não podem estar vazios.');
    }
    if (!await _authorize('Autorize o armazenamento seguro no IA JRA PROJECT')) {
      return false;
    }
    await _storage.write(key: 'jra.secret.$key', value: value);
    return true;
  }

  Future<String?> readSecret(String key) async {
    if (key.trim().isEmpty) return null;
    if (!await _authorize('Autorize o acesso ao cofre seguro do IA JRA PROJECT')) {
      return null;
    }
    return _storage.read(key: 'jra.secret.$key');
  }

  Future<bool> deleteSecret(String key) async {
    if (key.trim().isEmpty) return false;
    if (!await _authorize('Autorize a remoção da credencial selecionada')) {
      return false;
    }
    await _storage.delete(key: 'jra.secret.$key');
    return true;
  }

  Future<bool> containsSecret(String key) async {
    if (key.trim().isEmpty) return false;
    return await _storage.containsKey(key: 'jra.secret.$key');
  }

  Future<void> clearAll() async {
    if (!await _authorize('Confirme a limpeza de todas as credenciais locais')) {
      return;
    }
    // Uses a dedicated namespace prefix; do not call deleteAll(), which could
    // remove unrelated secrets owned by other features.
    final all = await _storage.readAll();
    for (final key in all.keys.where((key) => key.startsWith('jra.secret.'))) {
      await _storage.delete(key: key);
    }
  }
}
