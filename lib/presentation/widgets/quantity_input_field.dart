import 'package:gas_laws_app/presentation/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Campo numérico reutilizable con etiqueta de variable y selector de unidad.
class QuantityInputField<U extends Enum> extends StatelessWidget {
  const QuantityInputField({
    super.key,
    required this.symbol,
    required this.label,
    required this.controller,
    required this.selectedUnit,
    required this.availableUnits,
    required this.unitSymbolBuilder,
    required this.onUnitChanged,
    this.hintText = 'Dejar vacío para calcular',
    this.allowNegative = false,
    this.enabled = true,
    this.fieldKey,
    this.unitKey,
  });

  final String symbol;
  final String label;
  final TextEditingController controller;
  final U selectedUnit;
  final List<U> availableUnits;
  final String Function(U unit) unitSymbolBuilder;
  final ValueChanged<U> onUnitChanged;
  final String hintText;
  final bool allowNegative;
  final bool enabled;
  final Key? fieldKey;
  final Key? unitKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 44,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppTheme.primaryNavy.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.primaryNavy.withValues(alpha: 0.18),
            ),
          ),
          child: Text(
            symbol,
            style: const TextStyle(
              color: AppTheme.primaryNavy,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 3,
          child: TextField(
            key: fieldKey,
            controller: controller,
            enabled: enabled,
            keyboardType: TextInputType.numberWithOptions(
              decimal: true,
              signed: allowNegative,
            ),
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: label,
              hintText: hintText,
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 112,
          child: InputDecorator(
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<U>(
                key: unitKey,
                value: selectedUnit,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppTheme.primaryNavy,
                ),
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  fontFamilyFallback: AppTheme.mathFontFallback,
                  color: AppTheme.inkPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                ),
                items: availableUnits
                    .map(
                      (U unit) => DropdownMenuItem<U>(
                        value: unit,
                        child: Text(
                          unitSymbolBuilder(unit),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (U? next) {
                  if (next != null) {
                    onUnitChanged(next);
                  }
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
