/// Entidad de dominio para un gas real con constantes verificadas de Van der Waals.
///
/// Las constantes de biblioteca se almacenan con sus unidades primarias
/// verificadas del CRC Handbook of Chemistry and Physics:
/// - `aBarL2PerMol2` en bar·L²/mol²
/// - `bLPerMol` en L/mol
class GasSubstance {
  const GasSubstance({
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

  String get displayLabel => '$name ($formula)';

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is GasSubstance && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
