import 'package:gas_laws_app/core/math/number_formatter.dart';
import 'package:gas_laws_app/domain/entities/calculation_result.dart';
import 'package:gas_laws_app/domain/entities/calculation_step.dart';
import 'package:gas_laws_app/presentation/states/calculation_state.dart';
import 'package:gas_laws_app/presentation/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Tarjeta reactiva que presenta mensajes de validación, resultado destacado,
/// advertencias termodinámicas y el procedimiento matemático paso a paso.
class ResultProcedureCard extends StatelessWidget {
  const ResultProcedureCard({super.key, required this.state});

  final CalculationState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: switch (state) {
        CalculationInitial() => const _InitialHintCard(
          key: ValueKey<String>('state_initial'),
        ),
        CalculationError(:final String message, :final String? technicalDetail) =>
          _ErrorCard(
            key: const ValueKey<String>('state_error'),
            message: message,
            technicalDetail: technicalDetail,
          ),
        CalculationSuccess(:final CalculationResult result) => _SuccessCard(
          key: ValueKey<String>(
            'state_success_${result.targetVariable}_${result.value}',
          ),
          result: result,
        ),
      },
    );
  }
}

class _InitialHintCard extends StatelessWidget {
  const _InitialHintCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.info_outline_rounded,
            color: AppTheme.secondaryTeal,
            size: 22,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Ingresa los datos conocidos, elige las unidades correspondientes '
              'y deja exactamente un campo vacío para despejarlo automáticamente.',
              style: TextStyle(color: AppTheme.inkSecondary, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({
    super.key,
    required this.message,
    this.technicalDetail,
  });

  final String message;
  final String? technicalDetail;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('validation_error_card'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.errorSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.errorRed.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Row(
            children: <Widget>[
              Icon(
                Icons.error_outline_rounded,
                color: AppTheme.errorRed,
                size: 22,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Validación requerida',
                  style: TextStyle(
                    color: AppTheme.errorRed,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(
              color: Color(0xFF7F1D1D),
              fontSize: 14,
              height: 1.4,
            ),
          ),
          if (technicalDetail != null && technicalDetail!.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              'Detalle técnico: $technicalDetail',
              style: TextStyle(
                color: AppTheme.errorRed.withValues(alpha: 0.85),
                fontSize: 12.5,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SuccessCard extends StatelessWidget {
  const _SuccessCard({super.key, required this.result});

  final CalculationResult result;

  @override
  Widget build(BuildContext context) {
    final String formattedMain =
        '${NumberFormatter.format(result.value)} ${result.unitSymbol}';
    final String formattedSi =
        '${NumberFormatter.format(result.siValue)} ${result.siUnitSymbol}';

    return Column(
      key: const Key('calculation_result_card'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Resultado final destacado
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.successSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppTheme.successGreen.withValues(alpha: 0.4),
              width: 1.4,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    color: AppTheme.successGreen,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Resultado: ${result.targetLabel}',
                      style: const TextStyle(
                        color: AppTheme.successGreen,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SelectableText(
                '${result.targetVariable} = $formattedMain',
                key: const Key('result_main_value'),
                style: const TextStyle(
                  color: AppTheme.inkPrimary,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              if (result.unitSymbol != result.siUnitSymbol) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  'Equivalente SI: $formattedSi',
                  style: const TextStyle(
                    color: AppTheme.inkSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              if (result.metadata.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final MapEntry<String, String> entry
                        in result.metadata.entries)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.cardBorder),
                        ),
                        child: Text(
                          '${entry.key}: ${entry.value}',
                          style: const TextStyle(
                            color: AppTheme.inkPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),

        // Advertencias físicas / termodinámicas
        if (result.warnings.isNotEmpty) ...<Widget>[
          const SizedBox(height: 12),
          Container(
            key: const Key('thermodynamic_warning_card'),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.warningSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.warningBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Row(
                  children: <Widget>[
                    Icon(
                      Icons.warning_amber_rounded,
                      color: AppTheme.thermalAmber,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Nota termodinámica importante',
                        style: TextStyle(
                          color: Color(0xFF92400E),
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                for (final String warning in result.warnings)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      warning,
                      style: const TextStyle(
                        color: Color(0xFF78350F),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],

        // Procedimiento paso a paso dinámico
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Row(
                  children: <Widget>[
                    Icon(
                      Icons.format_list_numbered_rounded,
                      color: AppTheme.primaryNavy,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Procedimiento paso a paso',
                        style: TextStyle(
                          color: AppTheme.inkPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (int i = 0; i < result.steps.length; i++) ...<Widget>[
                  _StepItem(step: result.steps[i]),
                  if (i < result.steps.length - 1)
                    const Divider(height: 22, color: AppTheme.cardBorder),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StepItem extends StatelessWidget {
  const _StepItem({required this.step});

  final CalculationStep step;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppTheme.primaryNavy,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${step.order}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                step.title,
                style: const TextStyle(
                  color: AppTheme.inkPrimary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.surfaceIce,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.cardBorder),
          ),
          child: SelectableText(
            step.expression,
            style: const TextStyle(
              color: AppTheme.inkPrimary,
              fontSize: 13,
              fontFamily: 'monospace',
              height: 1.45,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          step.explanation,
          style: const TextStyle(
            color: AppTheme.inkSecondary,
            fontSize: 13,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}
