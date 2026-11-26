import 'package:gas_laws_app/domain/entities/calculation_step.dart';
import 'package:gas_laws_app/domain/entities/gas_law_type.dart';

/// Resultado inmutable de un cálculo termodinámico con trazabilidad completa.
class CalculationResult {
  const CalculationResult({
    required this.lawType,
    required this.targetVariable,
    required this.targetLabel,
    required this.value,
    required this.unitSymbol,
    required this.siValue,
    required this.siUnitSymbol,
    required this.steps,
    this.warnings = const <String>[],
    this.metadata = const <String, String>{},
  });

  final GasLawType lawType;
  final String targetVariable;
  final String targetLabel;
  final double value;
  final String unitSymbol;
  final double siValue;
  final String siUnitSymbol;
  final List<CalculationStep> steps;
  final List<String> warnings;
  final Map<String, String> metadata;
}
