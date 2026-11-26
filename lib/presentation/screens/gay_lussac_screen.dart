import 'package:gas_laws_app/core/converters/physical_units.dart';
import 'package:gas_laws_app/domain/entities/gas_law_type.dart';
import 'package:gas_laws_app/domain/usecases/calculate_gay_lussac_usecase.dart';
import 'package:gas_laws_app/presentation/controllers/gas_calculator_controller.dart';
import 'package:gas_laws_app/presentation/controllers/input_parser.dart';
import 'package:gas_laws_app/presentation/widgets/calculation_action_bar.dart';
import 'package:gas_laws_app/presentation/widgets/formula_banner.dart';
import 'package:gas_laws_app/presentation/widgets/quantity_input_field.dart';
import 'package:gas_laws_app/presentation/widgets/responsive_body.dart';
import 'package:gas_laws_app/presentation/widgets/result_procedure_card.dart';
import 'package:material_ui/material_ui.dart';

/// Pantalla del Módulo 3: Ley de Gay-Lussac (P₁ / T₁ = P₂ / T₂).
class GayLussacScreen extends StatefulWidget {
  const GayLussacScreen({
    super.key,
    required this.useCase,
    required this.controller,
  });

  final CalculateGayLussacUseCase useCase;
  final GasCalculatorController controller;

  @override
  State<GayLussacScreen> createState() => _GayLussacScreenState();
}

class _GayLussacScreenState extends State<GayLussacScreen> {
  final TextEditingController _p1Ctrl = TextEditingController();
  final TextEditingController _t1Ctrl = TextEditingController();
  final TextEditingController _p2Ctrl = TextEditingController();
  final TextEditingController _t2Ctrl = TextEditingController();

  PressureUnit _p1Unit = PressureUnit.atm;
  TemperatureUnit _t1Unit = TemperatureUnit.celsius;
  PressureUnit _p2Unit = PressureUnit.atm;
  TemperatureUnit _t2Unit = TemperatureUnit.celsius;

  @override
  void dispose() {
    _p1Ctrl.dispose();
    _t1Ctrl.dispose();
    _p2Ctrl.dispose();
    _t2Ctrl.dispose();
    widget.controller.dispose();
    super.dispose();
  }

  Future<void> _onCalculate() async {
    await widget.controller.runCalculation(
      executeUseCase: () {
        return widget.useCase.execute(
          GayLussacInput(
            p1: InputParser.parseOptional(_p1Ctrl.text, 'Presión inicial (P₁)'),
            p1Unit: _p1Unit,
            t1: InputParser.parseOptional(
              _t1Ctrl.text,
              'Temperatura inicial (T₁)',
            ),
            t1Unit: _t1Unit,
            p2: InputParser.parseOptional(_p2Ctrl.text, 'Presión final (P₂)'),
            p2Unit: _p2Unit,
            t2: InputParser.parseOptional(
              _t2Ctrl.text,
              'Temperatura final (T₂)',
            ),
            t2Unit: _t2Unit,
          ),
        );
      },
      buildInputsSummary: () => <String, String>{
        if (_p1Ctrl.text.trim().isNotEmpty)
          'P₁': '${_p1Ctrl.text.trim()} ${_p1Unit.symbol}',
        if (_t1Ctrl.text.trim().isNotEmpty)
          'T₁': '${_t1Ctrl.text.trim()} ${_t1Unit.symbol}',
        if (_p2Ctrl.text.trim().isNotEmpty)
          'P₂': '${_p2Ctrl.text.trim()} ${_p2Unit.symbol}',
        if (_t2Ctrl.text.trim().isNotEmpty)
          'T₂': '${_t2Ctrl.text.trim()} ${_t2Unit.symbol}',
      },
    );
  }

  void _onClear() {
    _p1Ctrl.clear();
    _t1Ctrl.clear();
    _p2Ctrl.clear();
    _t2Ctrl.clear();
    setState(() {
      _p1Unit = PressureUnit.atm;
      _t1Unit = TemperatureUnit.celsius;
      _p2Unit = PressureUnit.atm;
      _t2Unit = TemperatureUnit.celsius;
    });
    widget.controller.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(GasLawType.gayLussac.title)),
      body: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const FormulaBanner(
              lawType: GasLawType.gayLussac,
              helperBadge: 'Conversión automática °C → K (T[K] = T[°C] + 273.15)',
            ),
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
                      fieldKey: const Key('gay_lussac_p1_field'),
                      unitKey: const Key('gay_lussac_p1_unit'),
                    ),
                    const SizedBox(height: 12),
                    QuantityInputField<TemperatureUnit>(
                      symbol: 'T₁',
                      label: 'Temperatura inicial',
                      controller: _t1Ctrl,
                      selectedUnit: _t1Unit,
                      availableUnits: TemperatureUnit.values,
                      unitSymbolBuilder: (TemperatureUnit u) => u.symbol,
                      onUnitChanged: (TemperatureUnit u) =>
                          setState(() => _t1Unit = u),
                      allowNegative: true,
                      fieldKey: const Key('gay_lussac_t1_field'),
                      unitKey: const Key('gay_lussac_t1_unit'),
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
                      fieldKey: const Key('gay_lussac_p2_field'),
                      unitKey: const Key('gay_lussac_p2_unit'),
                    ),
                    const SizedBox(height: 12),
                    QuantityInputField<TemperatureUnit>(
                      symbol: 'T₂',
                      label: 'Temperatura final',
                      controller: _t2Ctrl,
                      selectedUnit: _t2Unit,
                      availableUnits: TemperatureUnit.values,
                      unitSymbolBuilder: (TemperatureUnit u) => u.symbol,
                      onUnitChanged: (TemperatureUnit u) =>
                          setState(() => _t2Unit = u),
                      allowNegative: true,
                      fieldKey: const Key('gay_lussac_t2_field'),
                      unitKey: const Key('gay_lussac_t2_unit'),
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
