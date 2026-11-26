import 'package:gas_laws_app/core/converters/physical_units.dart';
import 'package:gas_laws_app/core/converters/unit_converter.dart';
import 'package:gas_laws_app/core/math/number_formatter.dart';
import 'package:gas_laws_app/core/validators/physics_validator.dart';
import 'package:gas_laws_app/domain/entities/calculation_result.dart';
import 'package:gas_laws_app/domain/entities/calculation_step.dart';
import 'package:gas_laws_app/domain/entities/gas_law_type.dart';

/// DTO inmutable de entrada para la Ley Combinada: (P₁·V₁)/T₁ = (P₂·V₂)/T₂.
class CombinedGasInput {
  const CombinedGasInput({
    this.p1,
    this.p1Unit = PressureUnit.atm,
    this.v1,
    this.v1Unit = VolumeUnit.liter,
    this.t1,
    this.t1Unit = TemperatureUnit.celsius,
    this.p2,
    this.p2Unit = PressureUnit.atm,
    this.v2,
    this.v2Unit = VolumeUnit.liter,
    this.t2,
    this.t2Unit = TemperatureUnit.celsius,
  });

  final double? p1;
  final PressureUnit p1Unit;
  final double? v1;
  final VolumeUnit v1Unit;
  final double? t1;
  final TemperatureUnit t1Unit;
  final double? p2;
  final PressureUnit p2Unit;
  final double? v2;
  final VolumeUnit v2Unit;
  final double? t2;
  final TemperatureUnit t2Unit;
}

/// Caso de uso independiente para la Ley Combinada de los Gases (n constante).
class CalculateCombinedGasUseCase {
  const CalculateCombinedGasUseCase({
    this._converter = const UnitConverter(),
    this._validator = const PhysicsValidator(),
  });

  final UnitConverter _converter;
  final PhysicsValidator _validator;

  CalculationResult execute(CombinedGasInput input) {
    final String unknown = _validator.requireExactlyOneUnknown(
      <String, double?>{
        'P₁': input.p1,
        'V₁': input.v1,
        'T₁': input.t1,
        'P₂': input.p2,
        'V₂': input.v2,
        'T₂': input.t2,
      },
    );

    final double? p1Si = input.p1 == null
        ? null
        : _validatePressure(input.p1!, input.p1Unit, 'Presión inicial (P₁)');
    final double? v1Si = input.v1 == null
        ? null
        : _validateVolume(input.v1!, input.v1Unit, 'Volumen inicial (V₁)');
    final double? t1K = input.t1 == null
        ? null
        : _validateTemp(input.t1!, input.t1Unit, 'Temperatura inicial (T₁)');
    final double? p2Si = input.p2 == null
        ? null
        : _validatePressure(input.p2!, input.p2Unit, 'Presión final (P₂)');
    final double? v2Si = input.v2 == null
        ? null
        : _validateVolume(input.v2!, input.v2Unit, 'Volumen final (V₂)');
    final double? t2K = input.t2 == null
        ? null
        : _validateTemp(input.t2!, input.t2Unit, 'Temperatura final (T₂)');

    final List<String> conversionLines = <String>[
      if (input.p1 != null)
        'P₁ = ${NumberFormatter.format(input.p1!)} ${input.p1Unit.symbol} = ${NumberFormatter.format(p1Si!)} Pa',
      if (input.v1 != null)
        'V₁ = ${NumberFormatter.format(input.v1!)} ${input.v1Unit.symbol} = ${NumberFormatter.format(v1Si!)} m³',
      if (input.t1 != null) _formatTemp('T₁', input.t1!, input.t1Unit, t1K!),
      if (input.p2 != null)
        'P₂ = ${NumberFormatter.format(input.p2!)} ${input.p2Unit.symbol} = ${NumberFormatter.format(p2Si!)} Pa',
      if (input.v2 != null)
        'V₂ = ${NumberFormatter.format(input.v2!)} ${input.v2Unit.symbol} = ${NumberFormatter.format(v2Si!)} m³',
      if (input.t2 != null) _formatTemp('T₂', input.t2!, input.t2Unit, t2K!),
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
        final double denom = v1Si! * t2K!;
        _validator.requireNonZeroDenominator(denom, 'V₁ · T₂');
        resultSi = (p2Si! * v2Si! * t1K!) / denom;
        resultTarget = _converter.pressureFromSi(resultSi, input.p1Unit);
        targetLabel = 'Presión inicial (P₁)';
        targetUnitSymbol = input.p1Unit.symbol;
        siUnitSymbol = 'Pa';
        symbolicFormula = 'P₁ = (P₂ · V₂ · T₁) / (V₁ · T₂)';
        substitution =
            'P₁ = (${NumberFormatter.format(p2Si)} · ${NumberFormatter.format(v2Si)} · ${NumberFormatter.format(t1K)}) '
            '/ (${NumberFormatter.format(v1Si)} · ${NumberFormatter.format(t2K)}) = ${NumberFormatter.format(resultSi)} Pa';
      case 'V₁':
        final double denom = p1Si! * t2K!;
        _validator.requireNonZeroDenominator(denom, 'P₁ · T₂');
        resultSi = (p2Si! * v2Si! * t1K!) / denom;
        resultTarget = _converter.volumeFromSi(resultSi, input.v1Unit);
        targetLabel = 'Volumen inicial (V₁)';
        targetUnitSymbol = input.v1Unit.symbol;
        siUnitSymbol = 'm³';
        symbolicFormula = 'V₁ = (P₂ · V₂ · T₁) / (P₁ · T₂)';
        substitution =
            'V₁ = (${NumberFormatter.format(p2Si)} · ${NumberFormatter.format(v2Si)} · ${NumberFormatter.format(t1K)}) '
            '/ (${NumberFormatter.format(p1Si)} · ${NumberFormatter.format(t2K)}) = ${NumberFormatter.format(resultSi)} m³';
      case 'T₁':
        final double denom = p2Si! * v2Si!;
        _validator.requireNonZeroDenominator(denom, 'P₂ · V₂');
        resultSi = (p1Si! * v1Si! * t2K!) / denom;
        _validator.requireValidKelvin(resultSi, 'Temperatura inicial (T₁)');
        resultTarget = _converter.temperatureFromKelvin(resultSi, input.t1Unit);
        targetLabel = 'Temperatura inicial (T₁)';
        targetUnitSymbol = input.t1Unit.symbol;
        siUnitSymbol = 'K';
        symbolicFormula = 'T₁ = (P₁ · V₁ · T₂) / (P₂ · V₂)';
        substitution =
            'T₁ = (${NumberFormatter.format(p1Si)} · ${NumberFormatter.format(v1Si)} · ${NumberFormatter.format(t2K)}) '
            '/ (${NumberFormatter.format(p2Si)} · ${NumberFormatter.format(v2Si)}) = ${NumberFormatter.format(resultSi)} K';
      case 'P₂':
        final double denom = v2Si! * t1K!;
        _validator.requireNonZeroDenominator(denom, 'V₂ · T₁');
        resultSi = (p1Si! * v1Si! * t2K!) / denom;
        resultTarget = _converter.pressureFromSi(resultSi, input.p2Unit);
        targetLabel = 'Presión final (P₂)';
        targetUnitSymbol = input.p2Unit.symbol;
        siUnitSymbol = 'Pa';
        symbolicFormula = 'P₂ = (P₁ · V₁ · T₂) / (V₂ · T₁)';
        substitution =
            'P₂ = (${NumberFormatter.format(p1Si)} · ${NumberFormatter.format(v1Si)} · ${NumberFormatter.format(t2K)}) '
            '/ (${NumberFormatter.format(v2Si)} · ${NumberFormatter.format(t1K)}) = ${NumberFormatter.format(resultSi)} Pa';
      case 'V₂':
        final double denom = p2Si! * t1K!;
        _validator.requireNonZeroDenominator(denom, 'P₂ · T₁');
        resultSi = (p1Si! * v1Si! * t2K!) / denom;
        resultTarget = _converter.volumeFromSi(resultSi, input.v2Unit);
        targetLabel = 'Volumen final (V₂)';
        targetUnitSymbol = input.v2Unit.symbol;
        siUnitSymbol = 'm³';
        symbolicFormula = 'V₂ = (P₁ · V₁ · T₂) / (P₂ · T₁)';
        substitution =
            'V₂ = (${NumberFormatter.format(p1Si)} · ${NumberFormatter.format(v1Si)} · ${NumberFormatter.format(t2K)}) '
            '/ (${NumberFormatter.format(p2Si)} · ${NumberFormatter.format(t1K)}) = ${NumberFormatter.format(resultSi)} m³';
      default:
        final double denom = p1Si! * v1Si!;
        _validator.requireNonZeroDenominator(denom, 'P₁ · V₁');
        resultSi = (p2Si! * v2Si! * t1K!) / denom;
        _validator.requireValidKelvin(resultSi, 'Temperatura final (T₂)');
        resultTarget = _converter.temperatureFromKelvin(resultSi, input.t2Unit);
        targetLabel = 'Temperatura final (T₂)';
        targetUnitSymbol = input.t2Unit.symbol;
        siUnitSymbol = 'K';
        symbolicFormula = 'T₂ = (P₂ · V₂ · T₁) / (P₁ · V₁)';
        substitution =
            'T₂ = (${NumberFormatter.format(p2Si)} · ${NumberFormatter.format(v2Si)} · ${NumberFormatter.format(t1K)}) '
            '/ (${NumberFormatter.format(p1Si)} · ${NumberFormatter.format(v1Si)}) = ${NumberFormatter.format(resultSi)} K';
    }

    _validator.requireValidResult(resultSi, targetLabel);
    _validator.requireValidResult(resultTarget, targetLabel);

    final List<CalculationStep> steps = <CalculationStep>[
      CalculationStep(
        order: 1,
        title: 'Normalización al Sistema Internacional (Pa, m³, K)',
        expression: conversionLines.join('\n'),
        explanation:
            'Se unifican presiones, volúmenes y temperaturas absolutas (Kelvin) '
            'antes de aplicar la ley combinada.',
      ),
      CalculationStep(
        order: 2,
        title: 'Ecuación combinada y despeje de $unknown',
        expression: '(P₁ · V₁) / T₁ = (P₂ · V₂) / T₂   ⇒   $symbolicFormula',
        explanation:
            'Con cantidad de sustancia (n) fija, la relación P·V/T se conserva '
            'entre el estado 1 y el estado 2.',
      ),
      CalculationStep(
        order: 3,
        title: 'Sustitución y cálculo en SI',
        expression: substitution,
        explanation: 'Se evalúa el cociente garantizando denominadores positivos.',
      ),
      CalculationStep(
        order: 4,
        title: 'Resultado final en $targetUnitSymbol',
        expression:
            '$unknown = ${NumberFormatter.format(resultTarget)} $targetUnitSymbol',
        explanation: targetUnitSymbol == siUnitSymbol
            ? 'El resultado coincide directamente con la unidad solicitada.'
            : 'Se convierte ${NumberFormatter.format(resultSi)} $siUnitSymbol '
                'a $targetUnitSymbol.',
      ),
    ];

    return CalculationResult(
      lawType: GasLawType.combined,
      targetVariable: unknown,
      targetLabel: targetLabel,
      value: resultTarget,
      unitSymbol: targetUnitSymbol,
      siValue: resultSi,
      siUnitSymbol: siUnitSymbol,
      steps: steps,
    );
  }

  double _validatePressure(double value, PressureUnit unit, String label) {
    _validator.requireStrictlyPositive(value, label);
    return _converter.pressureToSi(value, unit);
  }

  double _validateVolume(double value, VolumeUnit unit, String label) {
    _validator.requireStrictlyPositive(value, label);
    return _converter.volumeToSi(value, unit);
  }

  double _validateTemp(double value, TemperatureUnit unit, String label) {
    _validator.requireFinite(value, label);
    final double kelvin = _converter.temperatureToKelvin(value, unit);
    _validator.requireValidKelvin(kelvin, label);
    return kelvin;
  }

  String _formatTemp(
    String symbol,
    double original,
    TemperatureUnit unit,
    double kelvin,
  ) {
    if (unit == TemperatureUnit.celsius) {
      return '$symbol = ${NumberFormatter.format(original)} °C + 273.15 = ${NumberFormatter.format(kelvin)} K';
    }
    return '$symbol = ${NumberFormatter.format(kelvin)} K';
  }
}
