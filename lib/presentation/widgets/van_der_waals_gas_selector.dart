import 'package:gas_laws_app/core/converters/physical_units.dart';
import 'package:gas_laws_app/core/math/number_formatter.dart';
import 'package:gas_laws_app/domain/entities/gas_substance.dart';
import 'package:gas_laws_app/presentation/controllers/van_der_waals_controller.dart';
import 'package:gas_laws_app/presentation/theme/app_theme.dart';
import 'package:gas_laws_app/presentation/widgets/quantity_input_field.dart';
import 'package:material_ui/material_ui.dart';

/// Selector de sustancia real (biblioteca verificada CRC) o ingreso manual
/// de constantes a y b para la ecuación de Van der Waals.
class VanDerWaalsGasSelector extends StatelessWidget {
  const VanDerWaalsGasSelector({
    super.key,
    required this.controller,
    required this.manualAController,
    required this.manualBController,
  });

  final VanDerWaalsController controller;
  final TextEditingController manualAController;
  final TextEditingController manualBController;

  @override
  Widget build(BuildContext context) {
    final GasSubstance? selectedGas = controller.selectedGas;
    final double? aCurrent = controller.selectedGasAInCurrentUnit;
    final double? bCurrent = controller.selectedGasBInCurrentUnit;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Row(
              children: <Widget>[
                Icon(
                  Icons.bubble_chart_outlined,
                  color: AppTheme.secondaryTeal,
                  size: 20,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Constantes del gas real (a y b)',
                    style: TextStyle(
                      color: AppTheme.inkPrimary,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                key: const Key('vdw_mode_selector'),
                segments: const <ButtonSegment<bool>>[
                  ButtonSegment<bool>(
                    value: false,
                    label: Text('Biblioteca'),
                    icon: Icon(Icons.menu_book_outlined, size: 18),
                  ),
                  ButtonSegment<bool>(
                    value: true,
                    label: Text('Manual'),
                    icon: Icon(Icons.tune_rounded, size: 18),
                  ),
                ],
                selected: <bool>{controller.isManualMode},
                onSelectionChanged: (Set<bool> selection) {
                  controller.setManualMode(selection.first);
                },
              ),
            ),
            const SizedBox(height: 14),
            if (!controller.isManualMode) ...<Widget>[
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Gas de la biblioteca (CRC Handbook)',
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<GasSubstance>(
                    key: const Key('vdw_gas_dropdown'),
                    value: selectedGas,
                    isExpanded: true,
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      fontFamilyFallback: AppTheme.mathFontFallback,
                      color: AppTheme.inkPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    items: controller.gases
                        .map(
                          (GasSubstance gas) => DropdownMenuItem<GasSubstance>(
                            value: gas,
                            child: Text(
                              gas.displayLabel,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (GasSubstance? gas) {
                      if (gas != null) {
                        controller.selectGas(gas);
                      }
                    },
                  ),
                ),
              ),
              if (selectedGas != null &&
                  aCurrent != null &&
                  bCurrent != null) ...<Widget>[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceIce,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        children: <Widget>[
                          Text(
                            'a = ${NumberFormatter.format(aCurrent)} ${controller.aUnit.symbol}',
                            style: const TextStyle(
                              color: AppTheme.inkPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          Text(
                            'b = ${NumberFormatter.format(bCurrent)} ${controller.bUnit.symbol}',
                            style: const TextStyle(
                              color: AppTheme.inkPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Fuente: ${selectedGas.sourceReference}',
                        style: const TextStyle(
                          color: AppTheme.inkSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ] else ...<Widget>[
              QuantityInputField<VanDerWaalsAUnit>(
                symbol: 'a',
                label: 'Constante de atracción (a)',
                hintText: 'Ej. 3.658',
                controller: manualAController,
                selectedUnit: controller.aUnit,
                availableUnits: VanDerWaalsAUnit.values,
                unitSymbolBuilder: (VanDerWaalsAUnit u) => u.symbol,
                onUnitChanged: controller.setAUnit,
                fieldKey: const Key('vdw_manual_a_field'),
                unitKey: const Key('vdw_a_unit_dropdown'),
              ),
              const SizedBox(height: 12),
              QuantityInputField<VanDerWaalsBUnit>(
                symbol: 'b',
                label: 'Covolumen excluido (b)',
                hintText: 'Ej. 0.0429',
                controller: manualBController,
                selectedUnit: controller.bUnit,
                availableUnits: VanDerWaalsBUnit.values,
                unitSymbolBuilder: (VanDerWaalsBUnit u) => u.symbol,
                onUnitChanged: controller.setBUnit,
                fieldKey: const Key('vdw_manual_b_field'),
                unitKey: const Key('vdw_b_unit_dropdown'),
              ),
            ],
            if (!controller.isManualMode) ...<Widget>[
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Unidad de a',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<VanDerWaalsAUnit>(
                          value: controller.aUnit,
                          isExpanded: true,
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            fontFamilyFallback: AppTheme.mathFontFallback,
                            color: AppTheme.inkPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                          items: VanDerWaalsAUnit.values
                              .map(
                                (VanDerWaalsAUnit u) =>
                                    DropdownMenuItem<VanDerWaalsAUnit>(
                                      value: u,
                                      child: Text(
                                        u.symbol,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                              )
                              .toList(),
                          onChanged: (VanDerWaalsAUnit? u) {
                            if (u != null) controller.setAUnit(u);
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Unidad de b',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<VanDerWaalsBUnit>(
                          value: controller.bUnit,
                          isExpanded: true,
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            fontFamilyFallback: AppTheme.mathFontFallback,
                            color: AppTheme.inkPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                          items: VanDerWaalsBUnit.values
                              .map(
                                (VanDerWaalsBUnit u) =>
                                    DropdownMenuItem<VanDerWaalsBUnit>(
                                      value: u,
                                      child: Text(
                                        u.symbol,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                              )
                              .toList(),
                          onChanged: (VanDerWaalsBUnit? u) {
                            if (u != null) controller.setBUnit(u);
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
