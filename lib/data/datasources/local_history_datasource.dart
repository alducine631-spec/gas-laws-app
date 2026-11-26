import 'dart:convert';

import 'package:gas_laws_app/data/datasources/key_value_storage.dart';
import 'package:gas_laws_app/data/models/calculation_record_model.dart';

/// Fuente de datos local que serializa el historial en JSON sobre `KeyValueStorage`.
class LocalHistoryDataSource {
  const LocalHistoryDataSource(this._storage);

  static const String _storageKey = 'gas_laws_calculation_history_v1';
  static const int maxStoredRecords = 50;

  final KeyValueStorage _storage;

  Future<List<CalculationRecordModel>> readAll() async {
    final String? raw = await _storage.readString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return <CalculationRecordModel>[];
    }

    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List<Object?>) {
        return <CalculationRecordModel>[];
      }

      final List<CalculationRecordModel> items = <CalculationRecordModel>[];
      for (final Object? entry in decoded) {
        if (entry is Map<Object?, Object?>) {
          final Map<String, Object?> typedMap = <String, Object?>{
            for (final MapEntry<Object?, Object?> pair in entry.entries)
              if (pair.key is String) pair.key! as String: pair.value,
          };
          items.add(CalculationRecordModel.fromJson(typedMap));
        }
      }
      return items;
    } on FormatException {
      return <CalculationRecordModel>[];
    }
  }

  Future<void> writeAll(List<CalculationRecordModel> records) async {
    final List<CalculationRecordModel> trimmed = records.length > maxStoredRecords
        ? records.sublist(0, maxStoredRecords)
        : records;
    final String encoded = jsonEncode(
      trimmed.map((CalculationRecordModel m) => m.toJson()).toList(),
    );
    await _storage.writeString(_storageKey, encoded);
  }

  Future<void> clear() async {
    await _storage.remove(_storageKey);
  }
}
