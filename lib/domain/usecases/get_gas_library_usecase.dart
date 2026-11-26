import 'package:gas_laws_app/domain/entities/gas_substance.dart';
import 'package:gas_laws_app/domain/repositories/gas_repository.dart';

/// Caso de uso para obtener el catálogo de gases reales con constantes verificadas.
class GetGasLibraryUseCase {
  const GetGasLibraryUseCase(this._repository);

  final GasRepository _repository;

  List<GasSubstance> execute() => _repository.getAllGases();

  GasSubstance? findById(String id) => _repository.findById(id);
}
