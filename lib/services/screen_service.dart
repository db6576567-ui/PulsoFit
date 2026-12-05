import 'package:flutter/services.dart';

class ScreenService {
  static const _channel = MethodChannel('pulsofit/screen');

  static Future<void> keepOn(bool value) async {
    try {
      await _channel.invokeMethod('keepOn', value);
    } catch (_) {
      // Plataforma sin soporte: se ignora.
    }
  }
}
