import 'package:flutter/foundation.dart';
import 'package:gas_laws_app/core/errors/gas_law_exception.dart';
import 'package:gas_laws_app/domain/entities/calculation_result.dart';
import 'package:gas_laws_app/domain/usecases/manage_history_usecase.dart';
import 'package:gas_laws_app/presentation/states/calculation_state.dart';

/// Controlador base de presentación para las pantallas de cálculo de leyes.
///
/// Orquesta la ejecución del caso de uso correspondiente, captura excepciones
/// de dominio tipadas y registra los resultados válidos en el historial local.
class GasCalculatorController extends ChangeNotifier {
  GasCalculatorController({required this._historyUseCase});

  final ManageHistoryUseCase _historyUseCase;

  CalculationState _state = const CalculationInitial();
  CalculationState get state => _state;

  /// Ejecuta el cálculo delegado, actualiza el estado y persiste en historial.
  Future<void> runCalculation({
    required CalculationResult Function() executeUseCase,
    required Map<String, String> Function() buildInputsSummary,
  }) async {
    try {
      final CalculationResult result = executeUseCase();
      _state = CalculationSuccess(result);
      notifyListeners();

      try {
        await _historyUseCase.recordCalculation(
          result: result,
          inputsSummary: buildInputsSummary(),
        );
      } catch (_) {
        // El fallo de almacenamiento nunca invalida un cálculo físico correcto.
      }
    } on GasLawException catch (error) {
      _state = CalculationError(
        message: error.message,
        technicalDetail: error.technicalDetail,
      );
      notifyListeners();
    } catch (error) {
      _state = CalculationError(
        message: 'Ocurrió un error inesperado al procesar el cálculo.',
        technicalDetail: error.toString(),
      );
      notifyListeners();
    }
  }

  /// Restablece el estado del cálculo al estado inicial limpio.
  void reset() {
    _state = const CalculationInitial();
    notifyListeners();
  }
}
