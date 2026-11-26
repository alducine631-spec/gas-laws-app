import 'dart:async';

import 'package:gas_laws_app/domain/entities/calculation_record.dart';
import 'package:gas_laws_app/presentation/controllers/history_controller.dart';
import 'package:gas_laws_app/presentation/theme/app_theme.dart';
import 'package:gas_laws_app/presentation/widgets/responsive_body.dart';
import 'package:material_ui/material_ui.dart';

/// Pantalla de historial local de cálculos realizados.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.controller});

  final HistoryController controller;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.controller.load());
  }

  @override
  void dispose() {
    widget.controller.dispose();
    super.dispose();
  }

  Future<void> _confirmClearAll() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Limpiar historial'),
          content: const Text(
            '¿Deseas eliminar todos los cálculos guardados localmente en este dispositivo?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              key: const Key('confirm_clear_history_button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Eliminar todo'),
            ),
          ],
        );
      },
    );

    if (confirmed ?? false) {
      await widget.controller.clearAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, Widget? child) {
        final List<CalculationRecord> records = widget.controller.records;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Historial de cálculos'),
            actions: <Widget>[
              if (records.isNotEmpty)
                IconButton(
                  key: const Key('clear_all_history_button'),
                  tooltip: 'Eliminar todo el historial',
                  icon: const Icon(Icons.delete_sweep_outlined),
                  onPressed: _confirmClearAll,
                ),
            ],
          ),
          body: ResponsiveBody(
            child: widget.controller.isLoading
                ? const Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : records.isEmpty
                ? _EmptyHistoryState(
                    onBackToMenu: () => Navigator.of(context).pop(),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        '${records.length} cálculo${records.length == 1 ? '' : 's'} guardado${records.length == 1 ? '' : 's'}',
                        style: const TextStyle(
                          color: AppTheme.inkSecondary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (int i = 0; i < records.length; i++) ...<Widget>[
                        _HistoryCard(
                          record: records[i],
                          onDelete: () =>
                              widget.controller.deleteRecord(records[i].id),
                        ),
                        if (i < records.length - 1) const SizedBox(height: 10),
                      ],
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _EmptyHistoryState extends StatelessWidget {
  const _EmptyHistoryState({required this.onBackToMenu});

  final VoidCallback onBackToMenu;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: <Widget>[
            const Icon(
              Icons.history_toggle_off_rounded,
              size: 48,
              color: AppTheme.inkSecondary,
            ),
            const SizedBox(height: 12),
            const Text(
              'Aún no hay cálculos guardados',
              style: TextStyle(
                color: AppTheme.inkPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Cada cálculo válido que realices en cualquiera de las seis leyes '
              'se almacenará automáticamente aquí para consulta rápida.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.inkSecondary, fontSize: 13.5),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onBackToMenu,
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('Volver al menú principal'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.record, required this.onDelete});

  final CalculationRecord record;
  final VoidCallback onDelete;

  String _formatDate(DateTime dt) {
    final String y = dt.year.toString();
    final String m = dt.month.toString().padLeft(2, '0');
    final String d = dt.day.toString().padLeft(2, '0');
    final String hh = dt.hour.toString().padLeft(2, '0');
    final String mm = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/$y $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryNavy.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    record.lawType.title,
                    style: const TextStyle(
                      color: AppTheme.primaryNavy,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _formatDate(record.timestamp),
                    style: const TextStyle(
                      color: AppTheme.inkSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Eliminar registro',
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppTheme.inkSecondary,
                    size: 20,
                  ),
                  onPressed: onDelete,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${record.targetVariable} = ${record.formattedResult}',
              style: const TextStyle(
                color: AppTheme.successGreen,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (record.inputsSummary.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  for (final MapEntry<String, String> entry
                      in record.inputsSummary.entries)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceIce,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.cardBorder),
                      ),
                      child: Text(
                        '${entry.key}: ${entry.value}',
                        style: const TextStyle(
                          color: AppTheme.inkPrimary,
                          fontSize: 12,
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
