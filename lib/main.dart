import 'package:gas_laws_app/app/app.dart';
import 'package:gas_laws_app/app/di.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final AppDependencies dependencies = AppDependencies.production();
  runApp(GasLawsApp(dependencies: dependencies));
}
