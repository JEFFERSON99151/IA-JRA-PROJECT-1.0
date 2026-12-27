import 'package:flutter/services.dart';

/// Android-only device telemetry exposed through a narrow, read-only channel.
class JRADeviceTelemetry {
  JRADeviceTelemetry._();
  static final JRADeviceTelemetry instance = JRADeviceTelemetry._();

  static const MethodChannel _channel = MethodChannel('jra/native');

  Future<Map<String, Object?>> read() async {
    final result = await _channel.invokeMapMethod<String, Object?>(
      'getDeviceTelemetry',
    );
    if (result == null) {
      throw const PlatformException(
        code: 'EMPTY_TELEMETRY',
        message: 'O Android não retornou dados de telemetria.',
      );
    }
    return result;
  }
}
