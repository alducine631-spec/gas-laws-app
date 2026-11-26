import 'package:gas_laws_app/core/converters/physical_units.dart';
import 'package:gas_laws_app/core/converters/unit_converter.dart';
import 'package:gas_laws_app/core/math/number_formatter.dart';
import 'package:gas_laws_app/core/validators/physics_validator.dart';
import 'package:gas_laws_app/domain/entities/calculation_result.dart';
import 'package:gas_laws_app/domain/entities/calculation_step.dart';
import 'package:gas_laws_app/domain/entities/gas_law_type.dart';

/// DTO inmutable de entrada para la Ley de Charles (V₁/T₁ = V₂/T₂).
class CharlesInput {
  const CharlesInput({
    this.v1,
    this.v1Unit = VolumeUnit.liter,
    this.t1,
    this.t1Unit = TemperatureUnit.celsius,
    this.v2,
    this.v2Unit = VolumeUnit.liter,
    this.t2,
    this.t2Unit = TemperatureUnit.celsius,
  });

  final double? v1;
  final VolumeUnit v1Unit;
  final double? t1;
  final TemperatureUnit t1Unit;
  final double? v2;
  final VolumeUnit v2Unit;
  final double? t2;
  final TemperatureUnit t2Unit;
}

/// Caso de uso independiente para la Ley de Charles (P y n constantes).
///
/// Toda operación térmica se ejecuta estrictamente en temperatura absoluta (K).
class CalculateCharlesUseCase {
  const CalculateCharlesUseCase({
    this._converter = const UnitConverter(),
    this._validator = const PhysicsValidator(),
  });

  final UnitConverter _converter;
  final PhysicsValidator _validator;

  CalculationResult execute(CharlesInput input) {
    final String unknown = _validator.requireExactlyOneUnknown(
      <String, double?>{
        'V₁': input.v1,
        'T₁': input.t1,
        'V₂': input.v2,
        'T₂': input.t2,
      },
    );

    final double? v1Si = input.v1 == null
        ? null
        : _validateAndConvertVolume(input.v1!, input.v1Unit, 'Volumen inicial (V₁)');
    final double? t1K = input.t1 == null
        ? null
        : _validateAndConvertTemperature(input.t1!, input.t1Unit, 'Temperatura inicial (T₁)');
    final double? v2Si = input.v2 == null
        ? null
        : _validateAndConvertVolume(input.v2!, input.v2Unit, 'Volumen final (V₂)');
    final double? t2K = input.t2 == null
        ? null
        : _validateAndConvertTemperature(input.t2!, input.t2Unit, 'Temperatura final (T₂)');

    final List<String> conversionLines = <String>[
      if (input.v1 != null)
        'V₁ = ${NumberFormatter.format(input.v1!)} ${input.v1Unit.symbol} '
            '= ${NumberFormatter.format(v1Si!)} m³',
      if (input.t1 != null) _formatTempConversion('T₁', input.t1!, input.t1Unit, t1K!),
      if (input.v2 != null)
        'V₂ = ${NumberFormatter.format(input.v2!)} ${input.v2Unit.symbol} '
            '= ${NumberFormatter.format(v2Si!)} m³',
      if (input.t2 != null) _formatTempConversion('T₂', input.t2!, input.t2Unit, t2K!),
    ];

    late final double resultSi;
    late final double resultTarget;
    late final String targetLabel;
    late final String targetUnitSymbol;
    late final String siUnitSymbol;
    late final String symbolicFormula;
    late final String substitution;

    switch (unknown) {
      case 'V₁':
        _validator.requireNonZeroDenominator(t2K!, 'T₂');
        resultSi = (v2Si! * t1K!) / t2K;
        resultTarget = _converter.volumeFromSi(resultSi, input.v1Unit);
        targetLabel = 'Volumen inicial (V₁)';
        targetUnitSymbol = input.v1Unit.symbol;
        siUnitSymbol = 'm³';
        symbolicFormula = 'V₁ = (V₂ · T₁) / T₂';
        substitution =
            'V₁ = (${NumberFormatter.format(v2Si)} m³ · ${NumberFormatter.format(t1K)} K) '
            '/ ${NumberFormatter.format(t2K)} K = ${NumberFormatter.format(resultSi)} m³';
      case 'T₁':
        _validator.requireNonZeroDenominator(v2Si!, 'V₂');
        resultSi = (v1Si! * t2K!) / v2Si;
        _validator.requireValidKelvin(resultSi, 'Temperatura inicial (T₁)');
        resultTarget = _converter.temperatureFromKelvin(resultSi, input.t1Unit);
        targetLabel = 'Temperatura inicial (T₁)';
        targetUnitSymbol = input.t1Unit.symbol;
        siUnitSymbol = 'K';
        symbolicFormula = 'T₁ = (V₁ · T₂) / V₂';
        substitution =
            'T₁ = (${NumberFormatter.format(v1Si)} m³ · ${NumberFormatter.format(t2K)} K) '
            '/ ${NumberFormatter.format(v2Si)} m³ = ${NumberFormatter.format(resultSi)} K';
      case 'V₂':
        _validator.requireNonZeroDenominator(t1K!, 'T₁');
        resultSi = (v1Si! * t2K!) / t1K;
        resultTarget = _converter.volumeFromSi(resultSi, input.v2Unit);
        targetLabel = 'Volumen final (V₂)';
        targetUnitSymbol = input.v2Unit.symbol;
        siUnitSymbol = 'm³';
        symbolicFormula = 'V₂ = (V₁ · T₂) / T₁';
        substitution =
            'V₂ = (${NumberFormatter.format(v1Si)} m³ · ${NumberFormatter.format(t2K)} K) '
            '/ ${NumberFormatter.format(t1K)} K = ${NumberFormatter.format(resultSi)} m³';
      default:
        _validator.requireNonZeroDenominator(v1Si!, 'V₁');
        resultSi = (v2Si! * t1K!) / v1Si;
        _validator.requireValidKelvin(resultSi, 'Temperatura final (T₂)');
        resultTarget = _converter.temperatureFromKelvin(resultSi, input.t2Unit);
        targetLabel = 'Temperatura final (T₂)';
        targetUnitSymbol = input.t2Unit.symbol;
        siUnitSymbol = 'K';
        symbolicFormula = 'T₂ = (V₂ · T₁) / V₁';
        substitution =
            'T₂ = (${NumberFormatter.format(v2Si)} m³ · ${NumberFormatter.format(t1K)} K) '
            '/ ${NumberFormatter.format(v1Si)} m³ = ${NumberFormatter.format(resultSi)} K';
    }

    _validator.requireValidResult(resultSi, targetLabel);
    _validator.requireValidResult(resultTarget, targetLabel);

    final List<CalculationStep> steps = <CalculationStep>[
      CalculationStep(
        order: 1,
        title: 'Conversión a unidades compatibles y escala Kelvin',
        expression: conversionLines.join('\n'),
        explanation:
            'La Ley de Charles exige temperatura absoluta (K = °C + 273.15) '
            'y volúmenes homogéneos antes de operar.',
      ),
      CalculationStep(
        order: 2,
        title: 'Ecuación y despeje de $unknown',
        expression: 'V₁ / T₁ = V₂ / T₂   ⇒   $symbolicFormula',
        explanation:
            'Se despeja la variable desconocida asumiendo presión y moles constantes.',
      ),
      CalculationStep(
        order: 3,
        title: 'Sustitución numérica en SI',
        expression: substitution,
        explanation: 'Se ejecuta la operación evitando divisiones entre cero.',
      ),
      CalculationStep(
        order: 4,
        title: 'Resultado final en $targetUnitSymbol',
        expression:
            '$unknown = ${NumberFormatter.format(resultTarget)} $targetUnitSymbol',
        explanation: targetUnitSymbol == siUnitSymbol
            ? 'El valor ya está expresado en $targetUnitSymbol.'
            : 'Se convierte ${NumberFormatter.format(resultSi)} $siUnitSymbol '
                'a $targetUnitSymbol.',
      ),
    ];

    return CalculationResult(
      lawType: GasLawType.charles,
      targetVariable: unknown,
      targetLabel: targetLabel,
      value: resultTarget,
      unitSymbol: targetUnitSymbol,
      siValue: resultSi,
      siUnitSymbol: siUnitSymbol,
      steps: steps,
    );
  }

  double _validateAndConvertVolume(double value, VolumeUnit unit, String label) {
    _validator.requireStrictlyPositive(value, label);
    return _converter.volumeToSi(value, unit);
  }

  double _validateAndConvertTemperature(
    double value,
    TemperatureUnit unit,
    String label,
  ) {
    _validator.requireFinite(value, label);
    final double kelvin = _converter.temperatureToKelvin(value, unit);
    _validator.requireValidKelvin(kelvin, label);
    return kelvin;
  }

  String _formatTempConversion(
    String symbol,
    double original,
    TemperatureUnit unit,
    double kelvin,
  ) {
    if (unit == TemperatureUnit.celsius) {
      return '$symbol = ${NumberFormatter.format(original)} °C + 273.15 '
          '= ${NumberFormatter.format(kelvin)} K';
    }
    return '$symbol = ${NumberFormatter.format(kelvin)} K';
  }
}
