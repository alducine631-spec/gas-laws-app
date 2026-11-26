import 'package:gas_laws_app/domain/entities/calculation_result.dart';

/// Estado inmutable y exhaustivo para las pantallas de cálculo.
sealed class CalculationState {
  const CalculationState();
}

/// Estado inicial antes de ejecutar un cálculo o tras limpiar el formulario.
final class CalculationInitial extends CalculationState {
  const CalculationInitial();
}

/// Estado con un resultado físico válido y su procedimiento paso a paso.
final class CalculationSuccess extends CalculationState {
  const CalculationSuccess(this.result);

  final CalculationResult result;
}

/// Estado de error de validación física, numérica o de formato.
final class CalculationError extends CalculationState {
  const CalculationError({
    required this.message,
    this.technicalDetail,
  });

  final String message;
  final String? technicalDetail;
}
