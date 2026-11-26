import 'package:gas_laws_app/core/constants/physical_constants.dart';
import 'package:gas_laws_app/core/errors/gas_law_exception.dart';

/// Validador centralizado de restricciones físicas y matemáticas.
class PhysicsValidator {
  const PhysicsValidator();

  /// Verifica que un número sea finito (descarta NaN e Infinity).
  void requireFinite(double value, String fieldLabel) {
    if (value.isNaN || value.isInfinite) {
      throw InvalidInputException(
        'El valor de $fieldLabel no es un número finito válido.',
        technicalDetail: 'Valor recibido: $value',
      );
    }
  }

  /// Verifica que una magnitud física (presión, volumen, moles) sea > 0.
  void requireStrictlyPositive(double value, String fieldLabel) {
    requireFinite(value, fieldLabel);
    if (value < 0) {
      throw PhysicalDomainException(
        '$fieldLabel no puede ser negativo (se ingresó $value).',
        technicalDetail: 'Restricción física: $fieldLabel > 0',
      );
    }
    if (value <= PhysicalConstants.zeroThreshold) {
      throw PhysicalDomainException(
        '$fieldLabel debe ser estrictamente mayor que cero.',
        technicalDetail: 'Valor recibido: $value',
      );
    }
  }

  /// Verifica que una constante física (como a o b de Van der Waals) sea >= 0.
  void requireNonNegative(double value, String fieldLabel) {
    requireFinite(value, fieldLabel);
    if (value < 0) {
      throw PhysicalDomainException(
        '$fieldLabel no puede ser negativo (se ingresó $value).',
        technicalDetail: 'Restricción física: $fieldLabel >= 0',
      );
    }
  }

  /// Verifica que una temperatura absoluta en Kelvin sea estrictamente > 0 K.
  void requireValidKelvin(double kelvinValue, String fieldLabel) {
    requireFinite(kelvinValue, fieldLabel);
    if (kelvinValue <= PhysicalConstants.zeroThreshold) {
      throw AbsoluteZeroException(
        '$fieldLabel debe ser estrictamente mayor que el cero absoluto '
        '(0 K o -273.15 °C).',
        technicalDetail:
            'Temperatura absoluta resultante: ${kelvinValue.toStringAsFixed(4)} K',
      );
    }
  }

  /// Garantiza que haya exactamente una incógnita (valor null) y devuelve su clave.
  String requireExactlyOneUnknown(Map<String, double?> variables) {
    final List<String> unknowns = <String>[
      for (final MapEntry<String, double?> entry in variables.entries)
        if (entry.value == null) entry.key,
    ];

    if (unknowns.isEmpty) {
      throw const UnknownSelectionException(
        'Debes dejar exactamente una variable vacía para despejarla. '
        'Actualmente todos los campos contienen datos.',
      );
    }

    if (unknowns.length > 1) {
      throw UnknownSelectionException(
        'Datos insuficientes: dejaste ${unknowns.length} variables vacías '
        '(${unknowns.join(', ')}). Deja exactamente una incógnita.',
        technicalDetail: 'Incógnitas detectadas: ${unknowns.join(', ')}',
      );
    }

    return unknowns.first;
  }

  /// Protege toda operación de división frente a divisores nulos o cercanos a cero.
  void requireNonZeroDenominator(double denominator, String expressionLabel) {
    requireFinite(denominator, expressionLabel);
    if (denominator.abs() <= PhysicalConstants.zeroThreshold) {
      throw DivisionByZeroException(
        'No es posible dividir entre cero en la expresión $expressionLabel.',
        technicalDetail: 'Denominador evaluado: $denominator',
      );
    }
  }

  /// Valida en Van der Waals que el volumen total exceda el covolumen excluido (V > nb).
  void requireVolumeGreaterThanExcluded({
    required double volumeM3,
    required double moles,
    required double bSiM3PerMol,
  }) {
    requireStrictlyPositive(volumeM3, 'Volumen (V)');
    requireStrictlyPositive(moles, 'Cantidad de sustancia (n)');
    requireNonNegative(bSiM3PerMol, 'Constante b');

    final double excludedVolume = moles * bSiM3PerMol;
    if (volumeM3 <= excludedVolume + PhysicalConstants.zeroThreshold * volumeM3) {
      throw PhysicalDomainException(
        'El volumen del recipiente (V) debe ser estrictamente mayor que el '
        'volumen excluido por las moléculas (n·b).',
        technicalDetail:
            'V = ${volumeM3.toStringAsExponential(4)} m³, '
            'n·b = ${excludedVolume.toStringAsExponential(4)} m³',
      );
    }
  }

  /// Valida que el resultado numérico calculado sea físicamente finito y válido.
  void requireValidResult(double value, String resultLabel) {
    if (value.isNaN || value.isInfinite) {
      throw NumericalConvergenceException(
        'El cálculo de $resultLabel produjo un desbordamiento o valor indefinido.',
        technicalDetail: 'Resultado evaluado: $value',
      );
    }
  }
}
