/// Jerarquía sellada de excepciones de dominio físico y matemático.
///
/// Centraliza el manejo de errores para no ocultar fallos numéricos ni
/// aceptar estados físicamente imposibles.
sealed class GasLawException implements Exception {
  const GasLawException({
    required this.code,
    required this.message,
    this.technicalDetail,
  });

  final String code;
  final String message;
  final String? technicalDetail;

  @override
  String toString() => technicalDetail == null
      ? 'GasLawException($code): $message'
      : 'GasLawException($code): $message [$technicalDetail]';
}

/// Error de formato o valor no finito (NaN, Infinity o texto no numérico).
final class InvalidInputException extends GasLawException {
  const InvalidInputException(String message, {super.technicalDetail})
    : super(code: 'INVALID_INPUT', message: message);
}

/// Error cuando no se dejó exactamente una variable desconocida por despejar.
final class UnknownSelectionException extends GasLawException {
  const UnknownSelectionException(String message, {super.technicalDetail})
    : super(code: 'UNKNOWN_SELECTION', message: message);
}

/// Error cuando una temperatura es igual o inferior al cero absoluto (0 K).
final class AbsoluteZeroException extends GasLawException {
  const AbsoluteZeroException(String message, {super.technicalDetail})
    : super(code: 'ABSOLUTE_ZERO', message: message);
}

/// Error de dominio físico (valores negativos, volumen <= nb, presión <= 0).
final class PhysicalDomainException extends GasLawException {
  const PhysicalDomainException(String message, {super.technicalDetail})
    : super(code: 'PHYSICAL_DOMAIN', message: message);
}

/// Error de división entre cero o denominador numéricamente nulo.
final class DivisionByZeroException extends GasLawException {
  const DivisionByZeroException(String message, {super.technicalDetail})
    : super(code: 'DIVISION_BY_ZERO', message: message);
}

/// Error cuando un algoritmo numérico no converge o no existe raíz física real.
final class NumericalConvergenceException extends GasLawException {
  const NumericalConvergenceException(String message, {super.technicalDetail})
    : super(code: 'NUMERICAL_CONVERGENCE', message: message);
}
