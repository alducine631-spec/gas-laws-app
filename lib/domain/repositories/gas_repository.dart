import 'package:gas_laws_app/domain/entities/gas_substance.dart';

/// Contrato de repositorio para consultar la biblioteca de gases reales.
abstract interface class GasRepository {
  List<GasSubstance> getAllGases();
  GasSubstance? findById(String id);
}
