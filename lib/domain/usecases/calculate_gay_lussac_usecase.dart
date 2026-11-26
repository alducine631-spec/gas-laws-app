import 'package:gas_laws_app/core/converters/physical_units.dart';
import 'package:gas_laws_app/core/converters/unit_converter.dart';
import 'package:gas_laws_app/core/math/number_formatter.dart';
import 'package:gas_laws_app/core/validators/physics_validator.dart';
import 'package:gas_laws_app/domain/entities/calculation_result.dart';
import 'package:gas_laws_app/domain/entities/calculation_step.dart';
import 'package:gas_laws_app/domain/entities/gas_law_type.dart';

/// DTO inmutable de entrada para la Ley de Gay-Lussac (P₁/T₁ = P₂/T₂).
class GayLussacInput {
  const GayLussacInput({
    this.p1,
    this.p1Unit = PressureUnit.atm,
    this.t1,
    this.t1Unit = TemperatureUnit.celsius,
    this.p2,
    this.p2Unit = PressureUnit.atm,
    this.t2,
    this.t2Unit = TemperatureUnit.celsius,
  });

  final double? p1;
  final PressureUnit p1Unit;
  final double? t1;
  final TemperatureUnit t1Unit;
  final double? p2;
  final PressureUnit p2Unit;
  final double? t2;
  final TemperatureUnit t2Unit;
}

/// Caso de uso independiente para la Ley de Gay-Lussac (V y n constantes).
///
/// Convierte toda temperatura automáticamente a Kelvin antes de operar.
class CalculateGayLussacUseCase {
  const CalculateGayLussacUseCase({
    this._converter = const UnitConverter(),
    this._validator = const PhysicsValidator(),
  });

  final UnitConverter _converter;
  final PhysicsValidator _validator;

  CalculationResult execute(GayLussacInput input) {
    final String unknown = _validator.requireExactlyOneUnknown(
      <String, double?>{
        'P₁': input.p1,
        'T₁': input.t1,
        'P₂': input.p2,
        'T₂': input.t2,
      },
    );

    final double? p1Si = input.p1 == null
        ? null
        : _validateAndConvertPressure(input.p1!, input.p1Unit, 'Presión inicial (P₁)');
    final double? t1K = input.t1 == null
        ? null
        : _validateAndConvertTemperature(input.t1!, input.t1Unit, 'Temperatura inicial (T₁)');
    final double? p2Si = input.p2 == null
        ? null
        : _validateAndConvertPressure(input.p2!, input.p2Unit, 'Presión final (P₂)');
    final double? t2K = input.t2 == null
        ? null
        : _validateAndConvertTemperature(input.t2!, input.t2Unit, 'Temperatura final (T₂)');

    final List<String> conversionLines = <String>[
      if (input.p1 != null)
        'P₁ = ${NumberFormatter.format(input.p1!)} ${input.p1Unit.symbol} '
            '= ${NumberFormatter.format(p1Si!)} Pa',
      if (input.t1 != null) _formatTempConversion('T₁', input.t1!, input.t1Unit, t1K!),
      if (input.p2 != null)
        'P₂ = ${NumberFormatter.format(input.p2!)} ${input.p2Unit.symbol} '
            '= ${NumberFormatter.format(p2Si!)} Pa',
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
      case 'P₁':
        _validator.requireNonZeroDenominator(t2K!, 'T₂');
        resultSi = (p2Si! * t1K!) / t2K;
        resultTarget = _converter.pressureFromSi(resultSi, input.p1Unit);
        targetLabel = 'Presión inicial (P₁)';
        targetUnitSymbol = input.p1Unit.symbol;
        siUnitSymbol = 'Pa';
        symbolicFormula = 'P₁ = (P₂ · T₁) / T₂';
        substitution =
            'P₁ = (${NumberFormatter.format(p2Si)} Pa · ${NumberFormatter.format(t1K)} K) '
            '/ ${NumberFormatter.format(t2K)} K = ${NumberFormatter.format(resultSi)} Pa';
      case 'T₁':
        _validator.requireNonZeroDenominator(p2Si!, 'P₂');
        resultSi = (p1Si! * t2K!) / p2Si;
        _validator.requireValidKelvin(resultSi, 'Temperatura inicial (T₁)');
        resultTarget = _converter.temperatureFromKelvin(resultSi, input.t1Unit);
        targetLabel = 'Temperatura inicial (T₁)';
        targetUnitSymbol = input.t1Unit.symbol;
        siUnitSymbol = 'K';
        symbolicFormula = 'T₁ = (P₁ · T₂) / P₂';
        substitution =
            'T₁ = (${NumberFormatter.format(p1Si)} Pa · ${NumberFormatter.format(t2K)} K) '
            '/ ${NumberFormatter.format(p2Si)} Pa = ${NumberFormatter.format(resultSi)} K';
      case 'P₂':
        _validator.requireNonZeroDenominator(t1K!, 'T₁');
        resultSi = (p1Si! * t2K!) / t1K;
        resultTarget = _converter.pressureFromSi(resultSi, input.p2Unit);
        targetLabel = 'Presión final (P₂)';
        targetUnitSymbol = input.p2Unit.symbol;
        siUnitSymbol = 'Pa';
        symbolicFormula = 'P₂ = (P₁ · T₂) / T₁';
        substitution =
            'P₂ = (${NumberFormatter.format(p1Si)} Pa · ${NumberFormatter.format(t2K)} K) '
            '/ ${NumberFormatter.format(t1K)} K = ${NumberFormatter.format(resultSi)} Pa';
      default:
        _validator.requireNonZeroDenominator(p1Si!, 'P₁');
        resultSi = (p2Si! * t1K!) / p1Si;
        _validator.requireValidKelvin(resultSi, 'Temperatura final (T₂)');
        resultTarget = _converter.temperatureFromKelvin(resultSi, input.t2Unit);
        targetLabel = 'Temperatura final (T₂)';
        targetUnitSymbol = input.t2Unit.symbol;
        siUnitSymbol = 'K';
        symbolicFormula = 'T₂ = (P₂ · T₁) / P₁';
        substitution =
            'T₂ = (${NumberFormatter.format(p2Si)} Pa · ${NumberFormatter.format(t1K)} K) '
            '/ ${NumberFormatter.format(p1Si)} Pa = ${NumberFormatter.format(resultSi)} K';
    }

    _validator.requireValidResult(resultSi, targetLabel);
    _validator.requireValidResult(resultTarget, targetLabel);

    final List<CalculationStep> steps = <CalculationStep>[
      CalculationStep(
        order: 1,
        title: 'Conversión a Pascales y escala Kelvin',
        expression: conversionLines.join('\n'),
        explanation:
            'La Ley de Gay-Lussac opera exclusivamente con temperatura absoluta '
            '(K = °C + 273.15) y presiones en unidades consistentes.',
      ),
      CalculationStep(
        order: 2,
        title: 'Ecuación y despeje de $unknown',
        expression: 'P₁ / T₁ = P₂ / T₂   ⇒   $symbolicFormula',
        explanation:
            'Se despeja la variable desconocida manteniendo volumen y moles constantes.',
      ),
      CalculationStep(
        order: 3,
        title: 'Sustitución numérica en SI',
        expression: substitution,
        explanation: 'Se realiza el cálculo comprobando denominadores no nulos.',
      ),
      CalculationStep(
        order: 4,
        title: 'Resultado final en $targetUnitSymbol',
        expression:
            '$unknown = ${NumberFormatter.format(resultTarget)} $targetUnitSymbol',
        explanation: targetUnitSymbol == siUnitSymbol
            ? 'El resultado ya está en la unidad seleccionada.'
            : 'Se convierte ${NumberFormatter.format(resultSi)} $siUnitSymbol '
                'a $targetUnitSymbol.',
      ),
    ];

    return CalculationResult(
      lawType: GasLawType.gayLussac,
      targetVariable: unknown,
      targetLabel: targetLabel,
      value: resultTarget,
      unitSymbol: targetUnitSymbol,
      siValue: resultSi,
      siUnitSymbol: siUnitSymbol,
      steps: steps,
    );
  }

  double _validateAndConvertPressure(
    double value,
    PressureUnit unit,
    String label,
  ) {
    _validator.requireStrictlyPositive(value, label);
    return _converter.pressureToSi(value, unit);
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
