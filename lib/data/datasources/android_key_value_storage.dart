import 'package:flutter/services.dart';
import 'package:gas_laws_app/data/datasources/key_value_storage.dart';

/// Almacenamiento local persistente respaldado por `SharedPreferences` nativo
/// de Android (`MODE_PRIVATE`) vía `MethodChannel`, sin dependencias de terceros.
class AndroidKeyValueStorage implements KeyValueStorage {
  AndroidKeyValueStorage({
    this._channel = const MethodChannel(
      'com.gaslaws.studio/local_storage',
    ),
  });

  final MethodChannel _channel;
  final Map<String, String> _fallbackCache = <String, String>{};

  @override
  Future<String?> readString(String key) async {
    try {
      final String? value = await _channel.invokeMethod<String>(
        'readString',
        <String, String>{'key': key},
      );
      if (value != null) {
        _fallbackCache[key] = value;
      }
      return value;
    } on MissingPluginException {
      return _fallbackCache[key];
    } on PlatformException {
      return _fallbackCache[key];
    }
  }

  @override
  Future<void> writeString(String key, String value) async {
    _fallbackCache[key] = value;
    try {
      await _channel.invokeMethod<void>(
        'writeString',
        <String, String>{'key': key, 'value': value},
      );
    } on MissingPluginException {
      // Mantiene persistencia en memoria durante entornos sin canal nativo.
    } on PlatformException {
      // Evita bloquear cálculos por fallos de E/S del dispositivo.
    }
  }

  @override
  Future<void> remove(String key) async {
    _fallbackCache.remove(key);
    try {
      await _channel.invokeMethod<void>(
        'remove',
        <String, String>{'key': key},
      );
    } on MissingPluginException {
      // No-op en entornos sin canal nativo.
    } on PlatformException {
      // No-op seguro.
    }
  }
}
