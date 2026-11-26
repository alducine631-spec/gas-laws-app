import 'package:gas_laws_app/app/di.dart';
import 'package:gas_laws_app/presentation/screens/boyle_screen.dart';
import 'package:gas_laws_app/presentation/screens/charles_screen.dart';
import 'package:gas_laws_app/presentation/screens/combined_gas_screen.dart';
import 'package:gas_laws_app/presentation/screens/gay_lussac_screen.dart';
import 'package:gas_laws_app/presentation/screens/history_screen.dart';
import 'package:gas_laws_app/presentation/screens/home_menu_screen.dart';
import 'package:gas_laws_app/presentation/screens/ideal_gas_screen.dart';
import 'package:gas_laws_app/presentation/screens/van_der_waals_screen.dart';
import 'package:gas_laws_app/presentation/screens/welcome_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Nombres de rutas centralizados de la aplicación.
abstract final class AppRoutes {
  static const String welcome = '/';
  static const String home = '/home';
  static const String boyle = '/law/boyle';
  static const String charles = '/law/charles';
  static const String gayLussac = '/law/gay-lussac';
  static const String combined = '/law/combined';
  static const String idealGas = '/law/ideal';
  static const String vanDerWaals = '/law/van-der-waals';
  static const String history = '/history';
}

/// Enrutador centralizado que construye cada pantalla con sus dependencias inyectadas.
class AppRouter {
  const AppRouter(this._dependencies);

  final AppDependencies _dependencies;

  Route<Object?> onGenerateRoute(RouteSettings settings) {
    final Widget page = switch (settings.name) {
      AppRoutes.welcome => const WelcomeScreen(),
      AppRoutes.home => const HomeMenuScreen(),
      AppRoutes.boyle => BoyleScreen(
        useCase: _dependencies.boyleUseCase,
        controller: _dependencies.createCalculatorController(),
      ),
      AppRoutes.charles => CharlesScreen(
        useCase: _dependencies.charlesUseCase,
        controller: _dependencies.createCalculatorController(),
      ),
      AppRoutes.gayLussac => GayLussacScreen(
        useCase: _dependencies.gayLussacUseCase,
        controller: _dependencies.createCalculatorController(),
      ),
      AppRoutes.combined => CombinedGasScreen(
        useCase: _dependencies.combinedGasUseCase,
        controller: _dependencies.createCalculatorController(),
      ),
      AppRoutes.idealGas => IdealGasScreen(
        useCase: _dependencies.idealGasUseCase,
        controller: _dependencies.createCalculatorController(),
        converter: _dependencies.converter,
      ),
      AppRoutes.vanDerWaals => VanDerWaalsScreen(
        controller: _dependencies.createVanDerWaalsController(),
      ),
      AppRoutes.history => HistoryScreen(
        controller: _dependencies.createHistoryController(),
      ),
      _ => const HomeMenuScreen(),
    };

    return MaterialPageRoute<Object?>(
      settings: settings,
      builder: (BuildContext context) => page,
    );
  }
}
