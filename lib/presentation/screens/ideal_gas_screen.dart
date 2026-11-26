import 'package:gas_laws_app/core/converters/physical_units.dart';
import 'package:gas_laws_app/core/converters/unit_converter.dart';
import 'package:gas_laws_app/core/math/number_formatter.dart';
import 'package:gas_laws_app/domain/entities/gas_law_type.dart';
import 'package:gas_laws_app/domain/usecases/calculate_ideal_gas_usecase.dart';
import 'package:gas_laws_app/presentation/controllers/gas_calculator_controller.dart';
import 'package:gas_laws_app/presentation/controllers/input_parser.dart';
import 'package:gas_laws_app/presentation/widgets/calculation_action_bar.dart';
import 'package:gas_laws_app/presentation/widgets/formula_banner.dart';
import 'package:gas_laws_app/presentation/widgets/quantity_input_field.dart';
import 'package:gas_laws_app/presentation/widgets/responsive_body.dart';
import 'package:gas_laws_app/presentation/widgets/result_procedure_card.dart';
import 'package:material_ui/material_ui.dart';

/// Pantalla del Módulo 5: Ley de los Gases Ideales (P · V = n · R · T).
class IdealGasScreen extends StatefulWidget {
  const IdealGasScreen({
    super.key,
    required this.useCase,
    required this.controller,
    this.converter = const UnitConverter(),
  });

  final CalculateIdealGasUseCase useCase;
  final GasCalculatorController controller;
  final UnitConverter converter;

  @override
  State<IdealGasScreen> createState() => _IdealGasScreenState();
}

class _IdealGasScreenState extends State<IdealGasScreen> {
  final TextEditingController _pCtrl = TextEditingController();
  final TextEditingController _vCtrl = TextEditingController();
  final TextEditingController _nCtrl = TextEditingController();
  final TextEditingController _tCtrl = TextEditingController();

  PressureUnit _pUnit = PressureUnit.atm;
  VolumeUnit _vUnit = VolumeUnit.liter;
  AmountUnit _nUnit = AmountUnit.mol;
  TemperatureUnit _tUnit = TemperatureUnit.kelvin;

  @override
  void dispose() {
    _pCtrl.dispose();
    _vCtrl.dispose();
    _nCtrl.dispose();
    _tCtrl.dispose();
    widget.controller.dispose();
    super.dispose();
  }

  Future<void> _onCalculate() async {
    await widget.controller.runCalculation(
      executeUseCase: () {
        return widget.useCase.execute(
          IdealGasInput(
            pressure: InputParser.parseOptional(_pCtrl.text, 'Presión (P)'),
            pressureUnit: _pUnit,
            volume: InputParser.parseOptional(_vCtrl.text, 'Volumen (V)'),
            volumeUnit: _vUnit,
            moles: InputParser.parseOptional(
              _nCtrl.text,
              'Cantidad de sustancia (n)',
            ),
            amountUnit: _nUnit,
            temperature: InputParser.parseOptional(
              _tCtrl.text,
              'Temperatura (T)',
            ),
            temperatureUnit: _tUnit,
          ),
        );
      },
      buildInputsSummary: () => <String, String>{
        if (_pCtrl.text.trim().isNotEmpty)
          'P': '${_pCtrl.text.trim()} ${_pUnit.symbol}',
        if (_vCtrl.text.trim().isNotEmpty)
          'V': '${_vCtrl.text.trim()} ${_vUnit.symbol}',
        if (_nCtrl.text.trim().isNotEmpty)
          'n': '${_nCtrl.text.trim()} ${_nUnit.symbol}',
        if (_tCtrl.text.trim().isNotEmpty)
          'T': '${_tCtrl.text.trim()} ${_tUnit.symbol}',
      },
    );
  }

  void _onClear() {
    _pCtrl.clear();
    _vCtrl.clear();
    _nCtrl.clear();
    _tCtrl.clear();
    setState(() {
      _pUnit = PressureUnit.atm;
      _vUnit = VolumeUnit.liter;
      _nUnit = AmountUnit.mol;
      _tUnit = TemperatureUnit.kelvin;
    });
    widget.controller.reset();
  }

  @override
  Widget build(BuildContext context) {
    final ({double value, String unitSymbol}) rCompatible = widget.converter
        .gasConstantFor(_pUnit, _vUnit);

    return Scaffold(
      appBar: AppBar(title: Text(GasLawType.idealGas.title)),
      body: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            FormulaBanner(
              lawType: GasLawType.idealGas,
              helperBadge:
                  'R compatible = ${NumberFormatter.format(rCompatible.value, significantDigits: 7)} ${rCompatible.unitSymbol}',
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Variables de estado (deja 1 incógnita vacía)',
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
                      fieldKey: const Key('ideal_p_field'),
                      unitKey: const Key('ideal_p_unit'),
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
                      fieldKey: const Key('ideal_v_field'),
                      unitKey: const Key('ideal_v_unit'),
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
                      fieldKey: const Key('ideal_n_field'),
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
                      fieldKey: const Key('ideal_t_field'),
                      unitKey: const Key('ideal_t_unit'),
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
