import 'package:gas_laws_app/core/constants/physical_constants.dart';
import 'package:gas_laws_app/core/converters/physical_units.dart';
import 'package:gas_laws_app/core/converters/unit_converter.dart';
import 'package:gas_laws_app/core/math/number_formatter.dart';
import 'package:gas_laws_app/core/validators/physics_validator.dart';
import 'package:gas_laws_app/domain/entities/calculation_result.dart';
import 'package:gas_laws_app/domain/entities/calculation_step.dart';
import 'package:gas_laws_app/domain/entities/gas_law_type.dart';

/// DTO inmutable de entrada para la Ley de los Gases Ideales (P·V = n·R·T).
class IdealGasInput {
  const IdealGasInput({
    this.pressure,
    this.pressureUnit = PressureUnit.atm,
    this.volume,
    this.volumeUnit = VolumeUnit.liter,
    this.moles,
    this.amountUnit = AmountUnit.mol,
    this.temperature,
    this.temperatureUnit = TemperatureUnit.kelvin,
  });

  final double? pressure;
  final PressureUnit pressureUnit;
  final double? volume;
  final VolumeUnit volumeUnit;
  final double? moles;
  final AmountUnit amountUnit;
  final double? temperature;
  final TemperatureUnit temperatureUnit;
}

/// Caso de uso independiente para la ecuación de estado de los gases ideales.
class CalculateIdealGasUseCase {
  const CalculateIdealGasUseCase({
    this._converter = const UnitConverter(),
    this._validator = const PhysicsValidator(),
  });

  final UnitConverter _converter;
  final PhysicsValidator _validator;

  CalculationResult execute(IdealGasInput input) {
    final String unknown = _validator.requireExactlyOneUnknown(
      <String, double?>{
        'P': input.pressure,
        'V': input.volume,
        'n': input.moles,
        'T': input.temperature,
      },
    );

    final double? pSi = input.pressure == null
        ? null
        : _validatePressure(input.pressure!, input.pressureUnit);
    final double? vSi = input.volume == null
        ? null
        : _validateVolume(input.volume!, input.volumeUnit);
    final double? nMol = input.moles == null
        ? null
        : _validateAmount(input.moles!, input.amountUnit);
    final double? tK = input.temperature == null
        ? null
        : _validateTemp(input.temperature!, input.temperatureUnit);

    final ({double value, String unitSymbol}) rCompatible = _converter
        .gasConstantFor(input.pressureUnit, input.volumeUnit);

    final List<String> conversionLines = <String>[
      if (input.pressure != null)
        'P = ${NumberFormatter.format(input.pressure!)} ${input.pressureUnit.symbol} '
            '= ${NumberFormatter.format(pSi!)} Pa',
      if (input.volume != null)
        'V = ${NumberFormatter.format(input.volume!)} ${input.volumeUnit.symbol} '
            '= ${NumberFormatter.format(vSi!)} m³',
      if (input.moles != null)
        'n = ${NumberFormatter.format(nMol!)} ${input.amountUnit.symbol}',
      if (input.temperature != null)
        input.temperatureUnit == TemperatureUnit.celsius
            ? 'T = ${NumberFormatter.format(input.temperature!)} °C + 273.15 '
                '= ${NumberFormatter.format(tK!)} K'
            : 'T = ${NumberFormatter.format(tK!)} K',
      'R (compatible) = ${NumberFormatter.format(rCompatible.value, significantDigits: 7)} ${rCompatible.unitSymbol}',
      'R (SI) = ${NumberFormatter.format(PhysicalConstants.rSi, significantDigits: 8)} Pa·m³/(mol·K)',
    ];

    late final double resultSi;
    late final double resultTarget;
    late final String targetLabel;
    late final String targetUnitSymbol;
    late final String siUnitSymbol;
    late final String symbolicFormula;
    late final String substitution;

    switch (unknown) {
      case 'P':
        _validator.requireNonZeroDenominator(vSi!, 'V');
        resultSi = (nMol! * PhysicalConstants.rSi * tK!) / vSi;
        resultTarget = _converter.pressureFromSi(resultSi, input.pressureUnit);
        targetLabel = 'Presión (P)';
        targetUnitSymbol = input.pressureUnit.symbol;
        siUnitSymbol = 'Pa';
        symbolicFormula = 'P = (n · R · T) / V';
        substitution =
            'P = (${NumberFormatter.format(nMol)} mol · ${NumberFormatter.format(PhysicalConstants.rSi, significantDigits: 7)} · ${NumberFormatter.format(tK)} K) '
            '/ ${NumberFormatter.format(vSi)} m³ = ${NumberFormatter.format(resultSi)} Pa';
      case 'V':
        _validator.requireNonZeroDenominator(pSi!, 'P');
        resultSi = (nMol! * PhysicalConstants.rSi * tK!) / pSi;
        resultTarget = _converter.volumeFromSi(resultSi, input.volumeUnit);
        targetLabel = 'Volumen (V)';
        targetUnitSymbol = input.volumeUnit.symbol;
        siUnitSymbol = 'm³';
        symbolicFormula = 'V = (n · R · T) / P';
        substitution =
            'V = (${NumberFormatter.format(nMol)} mol · ${NumberFormatter.format(PhysicalConstants.rSi, significantDigits: 7)} · ${NumberFormatter.format(tK)} K) '
            '/ ${NumberFormatter.format(pSi)} Pa = ${NumberFormatter.format(resultSi)} m³';
      case 'n':
        final double denom = PhysicalConstants.rSi * tK!;
        _validator.requireNonZeroDenominator(denom, 'R · T');
        resultSi = (pSi! * vSi!) / denom;
        resultTarget = _converter.amountFromSi(resultSi, input.amountUnit);
        targetLabel = 'Cantidad de sustancia (n)';
        targetUnitSymbol = input.amountUnit.symbol;
        siUnitSymbol = 'mol';
        symbolicFormula = 'n = (P · V) / (R · T)';
        substitution =
            'n = (${NumberFormatter.format(pSi)} Pa · ${NumberFormatter.format(vSi)} m³) '
            '/ (${NumberFormatter.format(PhysicalConstants.rSi, significantDigits: 7)} · ${NumberFormatter.format(tK)} K) = ${NumberFormatter.format(resultSi)} mol';
      default:
        final double denom = nMol! * PhysicalConstants.rSi;
        _validator.requireNonZeroDenominator(denom, 'n · R');
        resultSi = (pSi! * vSi!) / denom;
        _validator.requireValidKelvin(resultSi, 'Temperatura (T)');
        resultTarget = _converter.temperatureFromKelvin(
          resultSi,
          input.temperatureUnit,
        );
        targetLabel = 'Temperatura (T)';
        targetUnitSymbol = input.temperatureUnit.symbol;
        siUnitSymbol = 'K';
        symbolicFormula = 'T = (P · V) / (n · R)';
        substitution =
            'T = (${NumberFormatter.format(pSi)} Pa · ${NumberFormatter.format(vSi)} m³) '
            '/ (${NumberFormatter.format(nMol)} mol · ${NumberFormatter.format(PhysicalConstants.rSi, significantDigits: 7)}) = ${NumberFormatter.format(resultSi)} K';
    }

    _validator.requireValidResult(resultSi, targetLabel);
    _validator.requireValidResult(resultTarget, targetLabel);

    final List<CalculationStep> steps = <CalculationStep>[
      CalculationStep(
        order: 1,
        title: 'Datos, constante R compatible y conversión al SI',
        expression: conversionLines.join('\n'),
        explanation:
            'Se selecciona la constante universal R compatible con las unidades '
            'elegidas y se normaliza al SI (Pa, m³, K, mol) para máxima precisión.',
      ),
      CalculationStep(
        order: 2,
        title: 'Ecuación de gases ideales y despeje de $unknown',
        expression: 'P · V = n · R · T   ⇒   $symbolicFormula',
        explanation:
            'Se despeja algebraicamente la única incógnita del sistema.',
      ),
      CalculationStep(
        order: 3,
        title: 'Sustitución numérica en SI',
        expression: substitution,
        explanation:
            'Se evalúa la ecuación con R = 8.3144626 Pa·m³/(mol·K) (CODATA SI 2019).',
      ),
      CalculationStep(
        order: 4,
        title: 'Resultado final en $targetUnitSymbol',
        expression:
            '$unknown = ${NumberFormatter.format(resultTarget)} $targetUnitSymbol',
        explanation: targetUnitSymbol == siUnitSymbol
            ? 'El resultado ya corresponde a la unidad seleccionada.'
            : 'Se convierte ${NumberFormatter.format(resultSi)} $siUnitSymbol '
                'a $targetUnitSymbol.',
      ),
    ];

    return CalculationResult(
      lawType: GasLawType.idealGas,
      targetVariable: unknown,
      targetLabel: targetLabel,
      value: resultTarget,
      unitSymbol: targetUnitSymbol,
      siValue: resultSi,
      siUnitSymbol: siUnitSymbol,
      steps: steps,
      metadata: <String, String>{
        'Constante R compatible':
            '${NumberFormatter.format(rCompatible.value, significantDigits: 7)} ${rCompatible.unitSymbol}',
      },
    );
  }

  double _validatePressure(double value, PressureUnit unit) {
    _validator.requireStrictlyPositive(value, 'Presión (P)');
    return _converter.pressureToSi(value, unit);
  }

  double _validateVolume(double value, VolumeUnit unit) {
    _validator.requireStrictlyPositive(value, 'Volumen (V)');
    return _converter.volumeToSi(value, unit);
  }

  double _validateAmount(double value, AmountUnit unit) {
    _validator.requireStrictlyPositive(value, 'Cantidad de sustancia (n)');
    return _converter.amountToSi(value, unit);
  }

  double _validateTemp(double value, TemperatureUnit unit) {
    _validator.requireFinite(value, 'Temperatura (T)');
    final double kelvin = _converter.temperatureToKelvin(value, unit);
    _validator.requireValidKelvin(kelvin, 'Temperatura (T)');
    return kelvin;
  }
}
