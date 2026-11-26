import 'package:gas_laws_app/domain/entities/gas_substance.dart';

/// Modelo de datos para mapear gases reales del origen local hacia el dominio.
class GasSubstanceModel {
  const GasSubstanceModel({
    required this.id,
    required this.name,
    required this.formula,
    required this.aBarL2PerMol2,
    required this.bLPerMol,
    required this.sourceReference,
  });

  final String id;
  final String name;
  final String formula;
  final double aBarL2PerMol2;
  final double bLPerMol;
  final String sourceReference;

  GasSubstance toEntity() {
    return GasSubstance(
      id: id,
      name: name,
      formula: formula,
      aBarL2PerMol2: aBarL2PerMol2,
      bLPerMol: bLPerMol,
      sourceReference: sourceReference,
    );
  }
}
