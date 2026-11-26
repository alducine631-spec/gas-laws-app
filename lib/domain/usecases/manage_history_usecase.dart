import 'package:gas_laws_app/core/math/number_formatter.dart';
import 'package:gas_laws_app/domain/entities/calculation_record.dart';
import 'package:gas_laws_app/domain/entities/calculation_result.dart';
import 'package:gas_laws_app/domain/repositories/calculation_history_repository.dart';

/// Caso de uso para consultar, registrar y depurar el historial local de cálculos.
class ManageHistoryUseCase {
  const ManageHistoryUseCase(this._repository);

  final CalculationHistoryRepository _repository;

  Future<List<CalculationRecord>> loadAll() {
    return _repository.getHistory();
  }

  Future<void> recordCalculation({
    required CalculationResult result,
    required Map<String, String> inputsSummary,
    DateTime? timestamp,
  }) async {
    final DateTime now = timestamp ?? DateTime.now();
    final String formatted =
        '${NumberFormatter.format(result.value)} ${result.unitSymbol}';
    final CalculationRecord record = CalculationRecord(
      id: '${now.microsecondsSinceEpoch}_${result.lawType.id}_${result.targetVariable}',
      timestamp: now,
      lawType: result.lawType,
      targetVariable: result.targetVariable,
      formattedResult: formatted,
      summary: '${result.lawType.title}: ${result.targetVariable} = $formatted',
      inputsSummary: Map<String, String>.unmodifiable(inputsSummary),
    );
    await _repository.saveRecord(record);
  }

  Future<void> remove(String id) {
    return _repository.deleteRecord(id);
  }

  Future<void> clearAll() {
    return _repository.clearHistory();
  }
}
