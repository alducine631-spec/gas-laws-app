import 'package:material_ui/material_ui.dart';

/// Barra de acciones reutilizable: botón Calcular y botón Limpiar.
class CalculationActionBar extends StatelessWidget {
  const CalculationActionBar({
    super.key,
    required this.onCalculate,
    required this.onClear,
  });

  final VoidCallback onCalculate;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          flex: 3,
          child: FilledButton.icon(
            key: const Key('calculate_button'),
            onPressed: () {
              FocusScope.of(context).unfocus();
              onCalculate();
            },
            icon: const Icon(Icons.calculate_outlined),
            label: const Text('Calcular'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: OutlinedButton.icon(
            key: const Key('clear_button'),
            onPressed: () {
              FocusScope.of(context).unfocus();
              onClear();
            },
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Limpiar'),
          ),
        ),
      ],
    );
  }
}
