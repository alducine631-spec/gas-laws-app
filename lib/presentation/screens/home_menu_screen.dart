import 'package:gas_laws_app/app/router.dart';
import 'package:gas_laws_app/domain/entities/gas_law_type.dart';
import 'package:gas_laws_app/presentation/theme/app_theme.dart';
import 'package:gas_laws_app/presentation/widgets/law_menu_card.dart';
import 'package:gas_laws_app/presentation/widgets/responsive_body.dart';
import 'package:material_ui/material_ui.dart';

/// Menú principal que da acceso a los seis módulos de cálculo y al historial.
class HomeMenuScreen extends StatelessWidget {
  const HomeMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<_LawMenuItem> items = <_LawMenuItem>[
      const _LawMenuItem(
        lawType: GasLawType.boyle,
        route: AppRoutes.boyle,
        icon: Icons.compress_rounded,
        color: AppTheme.primaryNavy,
      ),
      const _LawMenuItem(
        lawType: GasLawType.charles,
        route: AppRoutes.charles,
        icon: Icons.thermostat_rounded,
        color: AppTheme.thermalAmber,
      ),
      const _LawMenuItem(
        lawType: GasLawType.gayLussac,
        route: AppRoutes.gayLussac,
        icon: Icons.speed_rounded,
        color: Color(0xFF0E7490),
      ),
      const _LawMenuItem(
        lawType: GasLawType.combined,
        route: AppRoutes.combined,
        icon: Icons.hub_outlined,
        color: Color(0xFF1D4ED8),
      ),
      const _LawMenuItem(
        lawType: GasLawType.idealGas,
        route: AppRoutes.idealGas,
        icon: Icons.grain_rounded,
        color: AppTheme.secondaryTeal,
      ),
      const _LawMenuItem(
        lawType: GasLawType.vanDerWaals,
        route: AppRoutes.vanDerWaals,
        icon: Icons.bubble_chart_rounded,
        color: Color(0xFF6D28D9),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Leyes de los Gases'),
        actions: <Widget>[
          IconButton(
            key: const Key('open_history_button'),
            tooltip: 'Historial de cálculos',
            icon: const Icon(Icons.history_rounded),
            onPressed: () {
              Navigator.of(context).pushNamed(AppRoutes.history);
            },
          ),
        ],
      ),
      body: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Selecciona un módulo de cálculo',
              style: TextStyle(
                color: AppTheme.inkPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Cada ley incluye conversión de unidades, validación física '
              'y procedimiento matemático paso a paso.',
              style: TextStyle(color: AppTheme.inkSecondary, fontSize: 13.5),
            ),
            const SizedBox(height: 16),
            for (int i = 0; i < items.length; i++) ...<Widget>[
              LawMenuCard(
                lawType: items[i].lawType,
                icon: items[i].icon,
                accentColor: items[i].color,
                onTap: () {
                  Navigator.of(context).pushNamed(items[i].route);
                },
              ),
              if (i < items.length - 1) const SizedBox(height: 12),
            ],
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                key: const Key('history_menu_tile'),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE0F2FE),
                  child: Icon(
                    Icons.history_rounded,
                    color: AppTheme.primaryNavy,
                  ),
                ),
                title: const Text(
                  'Historial de cálculos',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Consulta o depura tus cálculos recientes guardados localmente.',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).pushNamed(AppRoutes.history);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LawMenuItem {
  const _LawMenuItem({
    required this.lawType,
    required this.route,
    required this.icon,
    required this.color,
  });

  final GasLawType lawType;
  final String route;
  final IconData icon;
  final Color color;
}
