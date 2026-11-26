import 'package:gas_laws_app/domain/entities/gas_law_type.dart';

/// Entidad inmutable que representa una entrada persistida en el historial local.
class CalculationRecord {
  const CalculationRecord({
    required this.id,
    required this.timestamp,
    required this.lawType,
    required this.targetVariable,
    required this.formattedResult,
    required this.summary,
    required this.inputsSummary,
  });

  final String id;
  final DateTime timestamp;
  final GasLawType lawType;
  final String targetVariable;
  final String formattedResult;
  final String summary;
  final Map<String, String> inputsSummary;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CalculationRecord && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
