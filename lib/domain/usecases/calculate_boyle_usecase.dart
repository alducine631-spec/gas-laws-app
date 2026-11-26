import 'package:gas_laws_app/core/converters/physical_units.dart';
import 'package:gas_laws_app/core/converters/unit_converter.dart';
import 'package:gas_laws_app/core/math/number_formatter.dart';
import 'package:gas_laws_app/core/validators/physics_validator.dart';
import 'package:gas_laws_app/domain/entities/calculation_result.dart';
import 'package:gas_laws_app/domain/entities/calculation_step.dart';
import 'package:gas_laws_app/domain/entities/gas_law_type.dart';

/// DTO inmutable de entrada para la Ley de Boyle (P₁·V₁ = P₂·V₂).
class BoyleInput {
  const BoyleInput({
    this.p1,
    this.p1Unit = PressureUnit.atm,
    this.v1,
    this.v1Unit = VolumeUnit.liter,
    this.p2,
    this.p2Unit = PressureUnit.atm,
    this.v2,
    this.v2Unit = VolumeUnit.liter,
  });

  final double? p1;
  final PressureUnit p1Unit;
  final double? v1;
  final VolumeUnit v1Unit;
  final double? p2;
  final PressureUnit p2Unit;
  final double? v2;
  final VolumeUnit v2Unit;
}

/// Caso de uso independiente para la Ley de Boyle (T y n constantes).
class CalculateBoyleUseCase {
  const CalculateBoyleUseCase({
    this._converter = const UnitConverter(),
    this._validator = const PhysicsValidator(),
  });

  final UnitConverter _converter;
  final PhysicsValidator _validator;

  CalculationResult execute(BoyleInput input) {
    final String unknown = _validator.requireExactlyOneUnknown(
      <String, double?>{
        'P₁': input.p1,
        'V₁': input.v1,
        'P₂': input.p2,
        'V₂': input.v2,
      },
    );

    final double? p1Si = input.p1 == null
        ? null
        : _validateAndConvertPressure(input.p1!, input.p1Unit, 'Presión inicial (P₁)');
    final double? v1Si = input.v1 == null
        ? null
        : _validateAndConvertVolume(input.v1!, input.v1Unit, 'Volumen inicial (V₁)');
    final double? p2Si = input.p2 == null
        ? null
        : _validateAndConvertPressure(input.p2!, input.p2Unit, 'Presión final (P₂)');
    final double? v2Si = input.v2 == null
        ? null
        : _validateAndConvertVolume(input.v2!, input.v2Unit, 'Volumen final (V₂)');

    final List<String> conversionLines = <String>[
      if (input.p1 != null)
        'P₁ = ${NumberFormatter.format(input.p1!)} ${input.p1Unit.symbol} '
            '= ${NumberFormatter.format(p1Si!)} Pa',
      if (input.v1 != null)
        'V₁ = ${NumberFormatter.format(input.v1!)} ${input.v1Unit.symbol} '
            '= ${NumberFormatter.format(v1Si!)} m³',
      if (input.p2 != null)
        'P₂ = ${NumberFormatter.format(input.p2!)} ${input.p2Unit.symbol} '
            '= ${NumberFormatter.format(p2Si!)} Pa',
      if (input.v2 != null)
        'V₂ = ${NumberFormatter.format(input.v2!)} ${input.v2Unit.symbol} '
            '= ${NumberFormatter.format(v2Si!)} m³',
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
        _validator.requireNonZeroDenominator(v1Si!, 'V₁');
        resultSi = (p2Si! * v2Si!) / v1Si;
        resultTarget = _converter.pressureFromSi(resultSi, input.p1Unit);
        targetLabel = 'Presión inicial (P₁)';
        targetUnitSymbol = input.p1Unit.symbol;
        siUnitSymbol = 'Pa';
        symbolicFormula = 'P₁ = (P₂ · V₂) / V₁';
        substitution =
            'P₁ = (${NumberFormatter.format(p2Si)} Pa · ${NumberFormatter.format(v2Si)} m³) '
            '/ ${NumberFormatter.format(v1Si)} m³ = ${NumberFormatter.format(resultSi)} Pa';
      case 'V₁':
        _validator.requireNonZeroDenominator(p1Si!, 'P₁');
        resultSi = (p2Si! * v2Si!) / p1Si;
        resultTarget = _converter.volumeFromSi(resultSi, input.v1Unit);
        targetLabel = 'Volumen inicial (V₁)';
        targetUnitSymbol = input.v1Unit.symbol;
        siUnitSymbol = 'm³';
        symbolicFormula = 'V₁ = (P₂ · V₂) / P₁';
        substitution =
            'V₁ = (${NumberFormatter.format(p2Si)} Pa · ${NumberFormatter.format(v2Si)} m³) '
            '/ ${NumberFormatter.format(p1Si)} Pa = ${NumberFormatter.format(resultSi)} m³';
      case 'P₂':
        _validator.requireNonZeroDenominator(v2Si!, 'V₂');
        resultSi = (p1Si! * v1Si!) / v2Si;
        resultTarget = _converter.pressureFromSi(resultSi, input.p2Unit);
        targetLabel = 'Presión final (P₂)';
        targetUnitSymbol = input.p2Unit.symbol;
        siUnitSymbol = 'Pa';
        symbolicFormula = 'P₂ = (P₁ · V₁) / V₂';
        substitution =
            'P₂ = (${NumberFormatter.format(p1Si)} Pa · ${NumberFormatter.format(v1Si)} m³) '
            '/ ${NumberFormatter.format(v2Si)} m³ = ${NumberFormatter.format(resultSi)} Pa';
      default:
        _validator.requireNonZeroDenominator(p2Si!, 'P₂');
        resultSi = (p1Si! * v1Si!) / p2Si;
        resultTarget = _converter.volumeFromSi(resultSi, input.v2Unit);
        targetLabel = 'Volumen final (V₂)';
        targetUnitSymbol = input.v2Unit.symbol;
        siUnitSymbol = 'm³';
        symbolicFormula = 'V₂ = (P₁ · V₁) / P₂';
        substitution =
            'V₂ = (${NumberFormatter.format(p1Si)} Pa · ${NumberFormatter.format(v1Si)} m³) '
            '/ ${NumberFormatter.format(p2Si)} Pa = ${NumberFormatter.format(resultSi)} m³';
    }

    _validator.requireValidResult(resultSi, targetLabel);
    _validator.requireValidResult(resultTarget, targetLabel);

    final List<CalculationStep> steps = <CalculationStep>[
      CalculationStep(
        order: 1,
        title: 'Normalización de unidades al SI',
        expression: conversionLines.join('\n'),
        explanation:
            'Se unifican presiones en Pascales (Pa) y volúmenes en metros cúbicos '
            '(m³) para evitar incompatibilidad dimensional.',
      ),
      CalculationStep(
        order: 2,
        title: 'Ecuación y despeje de $unknown',
        expression: 'P₁ · V₁ = P₂ · V₂   ⇒   $symbolicFormula',
        explanation:
            'Se despeja automáticamente la única variable desconocida manteniendo '
            'temperatura y cantidad de sustancia constantes.',
      ),
      CalculationStep(
        order: 3,
        title: 'Sustitución y cálculo en SI',
        expression: substitution,
        explanation: 'Se evalúa la razón verificando que el denominador sea no nulo.',
      ),
      CalculationStep(
        order: 4,
        title: 'Resultado en la unidad seleccionada ($targetUnitSymbol)',
        expression:
            '$unknown = ${NumberFormatter.format(resultTarget)} $targetUnitSymbol',
        explanation: targetUnitSymbol == siUnitSymbol
            ? 'El resultado ya se encuentra expresado en la unidad solicitada.'
            : 'Se convierte ${NumberFormatter.format(resultSi)} $siUnitSymbol '
                'a $targetUnitSymbol.',
      ),
    ];

    return CalculationResult(
      lawType: GasLawType.boyle,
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

  double _validateAndConvertVolume(
    double value,
    VolumeUnit unit,
    String label,
  ) {
    _validator.requireStrictlyPositive(value, label);
    return _converter.volumeToSi(value, unit);
  }
}
