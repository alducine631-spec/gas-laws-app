/// Abstracción de almacenamiento clave-valor local (Principio DIP).
///
/// Permite inyectar almacenamiento nativo Android (`SharedPreferences`) en
/// producción y un almacén determinista en memoria en pruebas automatizadas.
abstract interface class KeyValueStorage {
  Future<String?> readString(String key);
  Future<void> writeString(String key, String value);
  Future<void> remove(String key);
}

/// Implementación en memoria para pruebas unitarias, integración y widgets.
class InMemoryKeyValueStorage implements KeyValueStorage {
  final Map<String, String> _store = <String, String>{};

  @override
  Future<String?> readString(String key) async => _store[key];

  @override
  Future<void> writeString(String key, String value) async {
    _store[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _store.remove(key);
  }
}
