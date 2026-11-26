import 'package:gas_laws_app/data/datasources/local_history_datasource.dart';
import 'package:gas_laws_app/data/models/calculation_record_model.dart';
import 'package:gas_laws_app/domain/entities/calculation_record.dart';
import 'package:gas_laws_app/domain/repositories/calculation_history_repository.dart';

/// Implementación del repositorio de historial de cálculos en almacenamiento local.
class CalculationHistoryRepositoryImpl implements CalculationHistoryRepository {
  const CalculationHistoryRepositoryImpl(this._dataSource);

  final LocalHistoryDataSource _dataSource;

  @override
  Future<List<CalculationRecord>> getHistory() async {
    final List<CalculationRecordModel> models = await _dataSource.readAll();
    return List<CalculationRecord>.unmodifiable(
      models.map((CalculationRecordModel m) => m.toEntity()),
    );
  }

  @override
  Future<void> saveRecord(CalculationRecord record) async {
    final List<CalculationRecordModel> existing = await _dataSource.readAll();
    final List<CalculationRecordModel> updated = <CalculationRecordModel>[
      CalculationRecordModel.fromEntity(record),
      ...existing.where((CalculationRecordModel item) => item.id != record.id),
    ];
    await _dataSource.writeAll(updated);
  }

  @override
  Future<void> deleteRecord(String id) async {
    final List<CalculationRecordModel> existing = await _dataSource.readAll();
    final List<CalculationRecordModel> filtered = existing
        .where((CalculationRecordModel item) => item.id != id)
        .toList();
    await _dataSource.writeAll(filtered);
  }

  @override
  Future<void> clearHistory() {
    return _dataSource.clear();
  }
}
