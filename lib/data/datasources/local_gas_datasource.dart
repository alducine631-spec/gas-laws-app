import 'package:gas_laws_app/data/models/gas_substance_model.dart';

/// Fuente de datos local con constantes de Van der Waals verificadas de la
/// literatura científica (CRC Handbook of Chemistry and Physics).
///
/// Unidades primarias de tabla:
/// - a en bar·L²/mol²
/// - b en L/mol
class LocalGasDataSource {
  const LocalGasDataSource();

  static const String _crcSource =
      'CRC Handbook of Chemistry and Physics (bar·L²/mol², L/mol)';

  static const List<GasSubstanceModel> _curatedGases = <GasSubstanceModel>[
    GasSubstanceModel(
      id: 'he',
      name: 'Helio',
      formula: 'He',
      aBarL2PerMol2: 0.0346,
      bLPerMol: 0.0238,
      sourceReference: _crcSource,
    ),
    GasSubstanceModel(
      id: 'h2',
      name: 'Hidrógeno',
      formula: 'H₂',
      aBarL2PerMol2: 0.2453,
      bLPerMol: 0.02651,
      sourceReference: _crcSource,
    ),
    GasSubstanceModel(
      id: 'ne',
      name: 'Neón',
      formula: 'Ne',
      aBarL2PerMol2: 0.208,
      bLPerMol: 0.0167,
      sourceReference: _crcSource,
    ),
    GasSubstanceModel(
      id: 'ar',
      name: 'Argón',
      formula: 'Ar',
      aBarL2PerMol2: 1.355,
      bLPerMol: 0.03201,
      sourceReference: _crcSource,
    ),
    GasSubstanceModel(
      id: 'n2',
      name: 'Nitrógeno',
      formula: 'N₂',
      aBarL2PerMol2: 1.370,
      bLPerMol: 0.0387,
      sourceReference: _crcSource,
    ),
    GasSubstanceModel(
      id: 'o2',
      name: 'Oxígeno',
      formula: 'O₂',
      aBarL2PerMol2: 1.382,
      bLPerMol: 0.0319,
      sourceReference: _crcSource,
    ),
    GasSubstanceModel(
      id: 'co',
      name: 'Monóxido de carbono',
      formula: 'CO',
      aBarL2PerMol2: 1.472,
      bLPerMol: 0.0395,
      sourceReference: _crcSource,
    ),
    GasSubstanceModel(
      id: 'ch4',
      name: 'Metano',
      formula: 'CH₄',
      aBarL2PerMol2: 2.303,
      bLPerMol: 0.0431,
      sourceReference: _crcSource,
    ),
    GasSubstanceModel(
      id: 'co2',
      name: 'Dióxido de carbono',
      formula: 'CO₂',
      aBarL2PerMol2: 3.658,
      bLPerMol: 0.0429,
      sourceReference: _crcSource,
    ),
    GasSubstanceModel(
      id: 'nh3',
      name: 'Amoníaco',
      formula: 'NH₃',
      aBarL2PerMol2: 4.225,
      bLPerMol: 0.03713,
      sourceReference: _crcSource,
    ),
    GasSubstanceModel(
      id: 'h2o',
      name: 'Vapor de agua',
      formula: 'H₂O',
      aBarL2PerMol2: 5.537,
      bLPerMol: 0.03049,
      sourceReference: _crcSource,
    ),
    GasSubstanceModel(
      id: 'cl2',
      name: 'Cloro',
      formula: 'Cl₂',
      aBarL2PerMol2: 6.343,
      bLPerMol: 0.05422,
      sourceReference: _crcSource,
    ),
  ];

  List<GasSubstanceModel> fetchCuratedGases() => _curatedGases;
}
