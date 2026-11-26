import 'package:gas_laws_app/app/di.dart';
import 'package:gas_laws_app/app/router.dart';
import 'package:gas_laws_app/presentation/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Widget raíz de Gas Laws Studio.
class GasLawsApp extends StatelessWidget {
  GasLawsApp({
    super.key,
    required this.dependencies,
    this.initialRoute = AppRoutes.welcome,
  }) : _router = AppRouter(dependencies);

  final AppDependencies dependencies;
  final String initialRoute;
  final AppRouter _router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gas Laws Studio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      initialRoute: initialRoute,
      onGenerateRoute: _router.onGenerateRoute,
    );
  }
}
