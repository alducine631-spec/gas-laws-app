import 'package:gas_laws_app/core/converters/physical_units.dart';
import 'package:gas_laws_app/domain/entities/gas_law_type.dart';
import 'package:gas_laws_app/presentation/controllers/van_der_waals_controller.dart';
import 'package:gas_laws_app/presentation/widgets/calculation_action_bar.dart';
import 'package:gas_laws_app/presentation/widgets/formula_banner.dart';
import 'package:gas_laws_app/presentation/widgets/quantity_input_field.dart';
import 'package:gas_laws_app/presentation/widgets/responsive_body.dart';
import 'package:gas_laws_app/presentation/widgets/result_procedure_card.dart';
import 'package:gas_laws_app/presentation/widgets/van_der_waals_gas_selector.dart';
import 'package:material_ui/material_ui.dart';

/// Pantalla del Módulo 6: Ecuación de Van der Waals para gases reales.
class VanDerWaalsScreen extends StatefulWidget {
  const VanDerWaalsScreen({super.key, required this.controller});

  final VanDerWaalsController controller;

  @override
  State<VanDerWaalsScreen> createState() => _VanDerWaalsScreenState();
}

class _VanDerWaalsScreenState extends State<VanDerWaalsScreen> {
  final TextEditingController _pCtrl = TextEditingController();
  final TextEditingController _vCtrl = TextEditingController();
  final TextEditingController _nCtrl = TextEditingController();
  final TextEditingController _tCtrl = TextEditingController();
  final TextEditingController _manualACtrl = TextEditingController();
  final TextEditingController _manualBCtrl = TextEditingController();

  PressureUnit _pUnit = PressureUnit.bar;
  VolumeUnit _vUnit = VolumeUnit.liter;
  AmountUnit _nUnit = AmountUnit.mol;
  TemperatureUnit _tUnit = TemperatureUnit.kelvin;

  @override
  void dispose() {
    _pCtrl.dispose();
    _vCtrl.dispose();
    _nCtrl.dispose();
    _tCtrl.dispose();
    _manualACtrl.dispose();
    _manualBCtrl.dispose();
    widget.controller.dispose();
    super.dispose();
  }

  Future<void> _onCalculate() async {
    await widget.controller.calculate(
      pressureText: _pCtrl.text,
      pressureUnit: _pUnit,
      volumeText: _vCtrl.text,
      volumeUnit: _vUnit,
      molesText: _nCtrl.text,
      temperatureText: _tCtrl.text,
      temperatureUnit: _tUnit,
      manualAText: _manualACtrl.text,
      manualBText: _manualBCtrl.text,
    );
  }

  void _onClear() {
    _pCtrl.clear();
    _vCtrl.clear();
    _nCtrl.clear();
    _tCtrl.clear();
    _manualACtrl.clear();
    _manualBCtrl.clear();
    setState(() {
      _pUnit = PressureUnit.bar;
      _vUnit = VolumeUnit.liter;
      _nUnit = AmountUnit.mol;
      _tUnit = TemperatureUnit.kelvin;
    });
    widget.controller.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(GasLawType.vanDerWaals.title)),
      body: ResponsiveBody(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (BuildContext context, Widget? child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const FormulaBanner(
                  lawType: GasLawType.vanDerWaals,
                  helperBadge:
                      'P y T: despeje directo • V y n: cúbica numérica (Newton-Raphson + Bisección)',
                ),
                const SizedBox(height: 16),
                VanDerWaalsGasSelector(
                  controller: widget.controller,
                  manualAController: _manualACtrl,
                  manualBController: _manualBCtrl,
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Variables del gas real (deja 1 incógnita vacía)',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 14),
                        QuantityInputField<PressureUnit>(
                          symbol: 'P',
                          label: 'Presión',
                          controller: _pCtrl,
                          selectedUnit: _pUnit,
                          availableUnits: PressureUnit.values,
                          unitSymbolBuilder: (PressureUnit u) => u.symbol,
                          onUnitChanged: (PressureUnit u) =>
                              setState(() => _pUnit = u),
                          fieldKey: const Key('vdw_p_field'),
                          unitKey: const Key('vdw_p_unit'),
                        ),
                        const SizedBox(height: 12),
                        QuantityInputField<VolumeUnit>(
                          symbol: 'V',
                          label: 'Volumen',
                          controller: _vCtrl,
                          selectedUnit: _vUnit,
                          availableUnits: VolumeUnit.values,
                          unitSymbolBuilder: (VolumeUnit u) => u.symbol,
                          onUnitChanged: (VolumeUnit u) =>
                              setState(() => _vUnit = u),
                          fieldKey: const Key('vdw_v_field'),
                          unitKey: const Key('vdw_v_unit'),
                        ),
                        const SizedBox(height: 12),
                        QuantityInputField<AmountUnit>(
                          symbol: 'n',
                          label: 'Moles (sustancia)',
                          controller: _nCtrl,
                          selectedUnit: _nUnit,
                          availableUnits: AmountUnit.values,
                          unitSymbolBuilder: (AmountUnit u) => u.symbol,
                          onUnitChanged: (AmountUnit u) =>
                              setState(() => _nUnit = u),
                          fieldKey: const Key('vdw_n_field'),
                        ),
                        const SizedBox(height: 12),
                        QuantityInputField<TemperatureUnit>(
                          symbol: 'T',
                          label: 'Temperatura',
                          controller: _tCtrl,
                          selectedUnit: _tUnit,
                          availableUnits: TemperatureUnit.values,
                          unitSymbolBuilder: (TemperatureUnit u) => u.symbol,
                          onUnitChanged: (TemperatureUnit u) =>
                              setState(() => _tUnit = u),
                          allowNegative: true,
                          fieldKey: const Key('vdw_t_field'),
                          unitKey: const Key('vdw_t_unit'),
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
                ResultProcedureCard(state: widget.controller.state),
              ],
            );
          },
        ),
      ),
    );
  }
}
