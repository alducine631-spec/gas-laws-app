import 'package:gas_laws_app/data/datasources/local_gas_datasource.dart';
import 'package:gas_laws_app/data/models/gas_substance_model.dart';
import 'package:gas_laws_app/domain/entities/gas_substance.dart';
import 'package:gas_laws_app/domain/repositories/gas_repository.dart';

/// Implementación del repositorio de gases reales sobre la fuente local curada.
class GasRepositoryImpl implements GasRepository {
  const GasRepositoryImpl({
    this._dataSource = const LocalGasDataSource(),
  });

  final LocalGasDataSource _dataSource;

  @override
  List<GasSubstance> getAllGases() {
    return List<GasSubstance>.unmodifiable(
      _dataSource.fetchCuratedGases().map(
        (GasSubstanceModel model) => model.toEntity(),
      ),
    );
  }

  @override
  GasSubstance? findById(String id) {
    for (final GasSubstanceModel model in _dataSource.fetchCuratedGases()) {
      if (model.id == id) {
        return model.toEntity();
      }
    }
    return null;
  }
}
