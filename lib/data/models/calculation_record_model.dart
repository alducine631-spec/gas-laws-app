import 'package:gas_laws_app/domain/entities/calculation_record.dart';
import 'package:gas_laws_app/domain/entities/gas_law_type.dart';

/// Modelo serializable en JSON para el historial local de cálculos.
class CalculationRecordModel {
  const CalculationRecordModel({
    required this.id,
    required this.timestampIso,
    required this.lawId,
    required this.targetVariable,
    required this.formattedResult,
    required this.summary,
    required this.inputsSummary,
  });

  factory CalculationRecordModel.fromEntity(CalculationRecord entity) {
    return CalculationRecordModel(
      id: entity.id,
      timestampIso: entity.timestamp.toIso8601String(),
      lawId: entity.lawType.id,
      targetVariable: entity.targetVariable,
      formattedResult: entity.formattedResult,
      summary: entity.summary,
      inputsSummary: Map<String, String>.from(entity.inputsSummary),
    );
  }

  factory CalculationRecordModel.fromJson(Map<String, Object?> json) {
    final Object? rawInputs = json['inputsSummary'];
    final Map<String, String> parsedInputs = <String, String>{};
    if (rawInputs is Map<Object?, Object?>) {
      for (final MapEntry<Object?, Object?> entry in rawInputs.entries) {
        if (entry.key is String && entry.value is String) {
          parsedInputs[entry.key! as String] = entry.value! as String;
        }
      }
    }

    return CalculationRecordModel(
      id: (json['id'] as String?) ?? '',
      timestampIso:
          (json['timestampIso'] as String?) ?? DateTime.now().toIso8601String(),
      lawId: (json['lawId'] as String?) ?? GasLawType.idealGas.id,
      targetVariable: (json['targetVariable'] as String?) ?? '',
      formattedResult: (json['formattedResult'] as String?) ?? '',
      summary: (json['summary'] as String?) ?? '',
      inputsSummary: parsedInputs,
    );
  }

  final String id;
  final String timestampIso;
  final String lawId;
  final String targetVariable;
  final String formattedResult;
  final String summary;
  final Map<String, String> inputsSummary;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'timestampIso': timestampIso,
      'lawId': lawId,
      'targetVariable': targetVariable,
      'formattedResult': formattedResult,
      'summary': summary,
      'inputsSummary': inputsSummary,
    };
  }

  CalculationRecord toEntity() {
    return CalculationRecord(
      id: id,
      timestamp: DateTime.tryParse(timestampIso) ?? DateTime.now(),
      lawType: GasLawType.fromId(lawId),
      targetVariable: targetVariable,
      formattedResult: formattedResult,
      summary: summary,
      inputsSummary: Map<String, String>.unmodifiable(inputsSummary),
    );
  }
}
