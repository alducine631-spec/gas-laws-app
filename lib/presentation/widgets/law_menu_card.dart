import 'package:gas_laws_app/domain/entities/gas_law_type.dart';
import 'package:gas_laws_app/presentation/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Tarjeta de módulo reutilizable para el menú principal de las seis leyes.
class LawMenuCard extends StatelessWidget {
  const LawMenuCard({
    super.key,
    required this.lawType,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  final GasLawType lawType;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('law_card_${lawType.id}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accentColor, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      lawType.title,
                      style: const TextStyle(
                        color: AppTheme.inkPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      lawType.subtitle,
                      style: const TextStyle(
                        color: AppTheme.inkSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceIce,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.cardBorder),
                      ),
                      child: Text(
                        lawType.formulaText,
                        style: TextStyle(
                          color: accentColor,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.inkSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
