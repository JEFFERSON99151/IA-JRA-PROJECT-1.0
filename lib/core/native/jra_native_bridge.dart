import 'dart:ffi';
import 'dart:io';

/// Dart binding to the Rust cdylib packaged in Android jniLibs.
final class JRANativeBridge {
  JRANativeBridge._();

  static DynamicLibrary? _library;
  static int? _abiVersion;

  static bool get isLoaded => _library != null;
  static int get abiVersion {
    final version = _abiVersion;
    if (version == null) {
      throw StateError('Biblioteca nativa JRA ainda não foi inicializada.');
    }
    return version;
  }

  static void initialize() {
    if (_library != null || !Platform.isAndroid) return;

    final library = DynamicLibrary.open('libjra_native.so');
    final versionFunction = library.lookupFunction<
        Uint32 Function(), int Function()>('jra_native_abi_version');
    final version = versionFunction();
    if (version != 1) {
      throw StateError('ABI nativa incompatível: $version (esperado: 1).');
    }
    _library = library;
    _abiVersion = version;
  }

  static int add(int left, int right) {
    final library = _library;
    if (library == null) {
      throw StateError('Biblioteca nativa JRA não está carregada.');
    }
    final nativeAdd = library.lookupFunction<
        Int32 Function(Int32, Int32), int Function(int, int)>('jra_native_add');
    return nativeAdd(left, right);
  }
}
