import 'package:gas_laws_app/core/converters/unit_converter.dart';
import 'package:gas_laws_app/core/math/root_finder.dart';
import 'package:gas_laws_app/core/validators/physics_validator.dart';
import 'package:gas_laws_app/data/datasources/android_key_value_storage.dart';
import 'package:gas_laws_app/data/datasources/key_value_storage.dart';
import 'package:gas_laws_app/data/datasources/local_gas_datasource.dart';
import 'package:gas_laws_app/data/datasources/local_history_datasource.dart';
import 'package:gas_laws_app/data/repositories/calculation_history_repository_impl.dart';
import 'package:gas_laws_app/data/repositories/gas_repository_impl.dart';
import 'package:gas_laws_app/domain/repositories/calculation_history_repository.dart';
import 'package:gas_laws_app/domain/repositories/gas_repository.dart';
import 'package:gas_laws_app/domain/usecases/calculate_boyle_usecase.dart';
import 'package:gas_laws_app/domain/usecases/calculate_charles_usecase.dart';
import 'package:gas_laws_app/domain/usecases/calculate_combined_gas_usecase.dart';
import 'package:gas_laws_app/domain/usecases/calculate_gay_lussac_usecase.dart';
import 'package:gas_laws_app/domain/usecases/calculate_ideal_gas_usecase.dart';
import 'package:gas_laws_app/domain/usecases/calculate_van_der_waals_usecase.dart';
import 'package:gas_laws_app/domain/usecases/get_gas_library_usecase.dart';
import 'package:gas_laws_app/domain/usecases/manage_history_usecase.dart';
import 'package:gas_laws_app/presentation/controllers/gas_calculator_controller.dart';
import 'package:gas_laws_app/presentation/controllers/history_controller.dart';
import 'package:gas_laws_app/presentation/controllers/van_der_waals_controller.dart';

/// Raíz de composición e inyección de dependencias por constructor.
class AppDependencies {
  AppDependencies({
    required this.converter,
    required this.validator,
    required this.rootFinder,
    required this.gasRepository,
    required this.historyRepository,
    required this.boyleUseCase,
    required this.charlesUseCase,
    required this.gayLussacUseCase,
    required this.combinedGasUseCase,
    required this.idealGasUseCase,
    required this.vanDerWaalsUseCase,
    required this.gasLibraryUseCase,
    required this.manageHistoryUseCase,
  });

  factory AppDependencies.production() {
    return AppDependencies._fromStorage(AndroidKeyValueStorage());
  }

  factory AppDependencies.forTesting({KeyValueStorage? storage}) {
    return AppDependencies._fromStorage(storage ?? InMemoryKeyValueStorage());
  }

  factory AppDependencies._fromStorage(KeyValueStorage storage) {
    const UnitConverter converter = UnitConverter();
    const PhysicsValidator validator = PhysicsValidator();
    const HybridRootFinder rootFinder = HybridRootFinder();

    const GasRepository gasRepository = GasRepositoryImpl(
      dataSource: LocalGasDataSource(),
    );
    final CalculationHistoryRepository historyRepository =
        CalculationHistoryRepositoryImpl(LocalHistoryDataSource(storage));

    return AppDependencies(
      converter: converter,
      validator: validator,
      rootFinder: rootFinder,
      gasRepository: gasRepository,
      historyRepository: historyRepository,
      boyleUseCase: const CalculateBoyleUseCase(
        converter: converter,
        validator: validator,
      ),
      charlesUseCase: const CalculateCharlesUseCase(
        converter: converter,
        validator: validator,
      ),
      gayLussacUseCase: const CalculateGayLussacUseCase(
        converter: converter,
        validator: validator,
      ),
      combinedGasUseCase: const CalculateCombinedGasUseCase(
        converter: converter,
        validator: validator,
      ),
      idealGasUseCase: const CalculateIdealGasUseCase(
        converter: converter,
        validator: validator,
      ),
      vanDerWaalsUseCase: const CalculateVanDerWaalsUseCase(
        converter: converter,
        validator: validator,
        rootFinder: rootFinder,
      ),
      gasLibraryUseCase: const GetGasLibraryUseCase(gasRepository),
      manageHistoryUseCase: ManageHistoryUseCase(historyRepository),
    );
  }

  final UnitConverter converter;
  final PhysicsValidator validator;
  final HybridRootFinder rootFinder;
  final GasRepository gasRepository;
  final CalculationHistoryRepository historyRepository;
  final CalculateBoyleUseCase boyleUseCase;
  final CalculateCharlesUseCase charlesUseCase;
  final CalculateGayLussacUseCase gayLussacUseCase;
  final CalculateCombinedGasUseCase combinedGasUseCase;
  final CalculateIdealGasUseCase idealGasUseCase;
  final CalculateVanDerWaalsUseCase vanDerWaalsUseCase;
  final GetGasLibraryUseCase gasLibraryUseCase;
  final ManageHistoryUseCase manageHistoryUseCase;

  GasCalculatorController createCalculatorController() {
    return GasCalculatorController(historyUseCase: manageHistoryUseCase);
  }

  VanDerWaalsController createVanDerWaalsController() {
    return VanDerWaalsController(
      historyUseCase: manageHistoryUseCase,
      gasLibraryUseCase: gasLibraryUseCase,
      vanDerWaalsUseCase: vanDerWaalsUseCase,
      converter: converter,
    );
  }

  HistoryController createHistoryController() {
    return HistoryController(historyUseCase: manageHistoryUseCase);
  }
}
