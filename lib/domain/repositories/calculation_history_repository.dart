import 'package:gas_laws_app/domain/entities/calculation_record.dart';

/// Contrato de repositorio para la persistencia local del historial de cálculos.
abstract interface class CalculationHistoryRepository {
  Future<List<CalculationRecord>> getHistory();
  Future<void> saveRecord(CalculationRecord record);
  Future<void> deleteRecord(String id);
  Future<void> clearHistory();
}
