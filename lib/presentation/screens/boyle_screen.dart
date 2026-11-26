import 'package:gas_laws_app/core/converters/physical_units.dart';
import 'package:gas_laws_app/domain/entities/gas_law_type.dart';
import 'package:gas_laws_app/domain/usecases/calculate_boyle_usecase.dart';
import 'package:gas_laws_app/presentation/controllers/gas_calculator_controller.dart';
import 'package:gas_laws_app/presentation/controllers/input_parser.dart';
import 'package:gas_laws_app/presentation/widgets/calculation_action_bar.dart';
import 'package:gas_laws_app/presentation/widgets/formula_banner.dart';
import 'package:gas_laws_app/presentation/widgets/quantity_input_field.dart';
import 'package:gas_laws_app/presentation/widgets/responsive_body.dart';
import 'package:gas_laws_app/presentation/widgets/result_procedure_card.dart';
import 'package:material_ui/material_ui.dart';

/// Pantalla del Módulo 1: Ley de Boyle (P₁ · V₁ = P₂ · V₂).
class BoyleScreen extends StatefulWidget {
  const BoyleScreen({
    super.key,
    required this.useCase,
    required this.controller,
  });

  final CalculateBoyleUseCase useCase;
  final GasCalculatorController controller;

  @override
  State<BoyleScreen> createState() => _BoyleScreenState();
}

class _BoyleScreenState extends State<BoyleScreen> {
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _v1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _v2Ctrl = TextEditingController();

  PressureUnit _p1Unit = PressureUnit.atm;
  VolumeUnit _v1Unit = VolumeUnit.liter;
  PressureUnit _p2Unit = PressureUnit.atm;
  VolumeUnit _v2Unit = VolumeUnit.liter;

  @override
  void dispose() {
    _p1Ctrl.dispose();
    _v1Ctrl.dispose();
    _p2Ctrl.dispose();
    _v2Ctrl.dispose();
    widget.controller.dispose();
    super.dispose();
  }

  Future<void> _onCalculate() async {
    await widget.controller.runCalculation(
      executeUseCase: () {
        return widget.useCase.execute(
          BoyleInput(
            p1: InputParser.parseOptional(_p1Ctrl.text, 'Presión inicial (P₁)'),
            p1Unit: _p1Unit,
            v1: InputParser.parseOptional(_v1Ctrl.text, 'Volumen inicial (V₁)'),
            v1Unit: _v1Unit,
            p2: InputParser.parseOptional(_p2Ctrl.text, 'Presión final (P₂)'),
            p2Unit: _p2Unit,
            v2: InputParser.parseOptional(_v2Ctrl.text, 'Volumen final (V₂)'),
            v2Unit: _v2Unit,
          ),
        );
      },
      buildInputsSummary: () => <String, String>{
        if (_p1Ctrl.text.trim().isNotEmpty)
          'P₁': '${_p1Ctrl.text.trim()} ${_p1Unit.symbol}',
        if (_v1Ctrl.text.trim().isNotEmpty)
          'V₁': '${_v1Ctrl.text.trim()} ${_v1Unit.symbol}',
        if (_p2Ctrl.text.trim().isNotEmpty)
          'P₂': '${_p2Ctrl.text.trim()} ${_p2Unit.symbol}',
        if (_v2Ctrl.text.trim().isNotEmpty)
          'V₂': '${_v2Ctrl.text.trim()} ${_v2Unit.symbol}',
      },
    );
  }

  void _onClear() {
    _p1Ctrl.clear();
    _v1Ctrl.clear();
    _p2Ctrl.clear();
    _v2Ctrl.clear();
    setState(() {
      _p1Unit = PressureUnit.atm;
      _v1Unit = VolumeUnit.liter;
      _p2Unit = PressureUnit.atm;
      _v2Unit = VolumeUnit.liter;
    });
    widget.controller.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(GasLawType.boyle.title)),
      body: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const FormulaBanner(lawType: GasLawType.boyle),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Datos de estado (deja 1 incógnita vacía)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 14),
                    QuantityInputField<PressureUnit>(
                      symbol: 'P₁',
                      label: 'Presión inicial',
                      controller: _p1Ctrl,
                      selectedUnit: _p1Unit,
                      availableUnits: PressureUnit.values,
                      unitSymbolBuilder: (PressureUnit u) => u.symbol,
                      onUnitChanged: (PressureUnit u) =>
                          setState(() => _p1Unit = u),
                      fieldKey: const Key('boyle_p1_field'),
                      unitKey: const Key('boyle_p1_unit'),
                    ),
                    const SizedBox(height: 12),
                    QuantityInputField<VolumeUnit>(
                      symbol: 'V₁',
                      label: 'Volumen inicial',
                      controller: _v1Ctrl,
                      selectedUnit: _v1Unit,
                      availableUnits: VolumeUnit.values,
                      unitSymbolBuilder: (VolumeUnit u) => u.symbol,
                      onUnitChanged: (VolumeUnit u) =>
                          setState(() => _v1Unit = u),
                      fieldKey: const Key('boyle_v1_field'),
                      unitKey: const Key('boyle_v1_unit'),
                    ),
                    const SizedBox(height: 12),
                    QuantityInputField<PressureUnit>(
                      symbol: 'P₂',
                      label: 'Presión final',
                      controller: _p2Ctrl,
                      selectedUnit: _p2Unit,
                      availableUnits: PressureUnit.values,
                      unitSymbolBuilder: (PressureUnit u) => u.symbol,
                      onUnitChanged: (PressureUnit u) =>
                          setState(() => _p2Unit = u),
                      fieldKey: const Key('boyle_p2_field'),
                      unitKey: const Key('boyle_p2_unit'),
                    ),
                    const SizedBox(height: 12),
                    QuantityInputField<VolumeUnit>(
                      symbol: 'V₂',
                      label: 'Volumen final',
                      controller: _v2Ctrl,
                      selectedUnit: _v2Unit,
                      availableUnits: VolumeUnit.values,
                      unitSymbolBuilder: (VolumeUnit u) => u.symbol,
                      onUnitChanged: (VolumeUnit u) =>
                          setState(() => _v2Unit = u),
                      fieldKey: const Key('boyle_v2_field'),
                      unitKey: const Key('boyle_v2_unit'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            CalculationActionBar(
              onCalculate: () => _onCalculate(),
              onClear: _onClear,
            ),
            const SizedBox(height: 16),
            ListenableBuilder(
              listenable: widget.controller,
              builder: (BuildContext context, Widget? child) {
                return ResultProcedureCard(state: widget.controller.state);
              },
            ),
          ],
        ),
      ),
    );
  }
}
