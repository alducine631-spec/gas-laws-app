import 'package:gas_laws_app/app/router.dart';
import 'package:gas_laws_app/presentation/theme/app_theme.dart';
import 'package:gas_laws_app/presentation/widgets/responsive_body.dart';
import 'package:material_ui/material_ui.dart';

/// Pantalla de bienvenida con identidad visual científica y acceso directo al menú.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[
              Color(0xFF0A2A43),
              AppTheme.primaryNavy,
              Color(0xFF0E5C73),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ResponsiveBody(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: 16),
              Center(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.28),
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.science_rounded,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Gas Laws Studio',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Simulador y solucionador profesional de leyes de los gases '
                'ideales y reales (ecuación de Van der Waals).',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.88),
                  fontSize: 15.5,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 28),
              const _FeatureTile(
                icon: Icons.functions_rounded,
                title: '6 módulos termodinámicos completos',
                subtitle:
                    'Boyle, Charles, Gay-Lussac, Combinada, Gases Ideales y Van der Waals.',
              ),
              const SizedBox(height: 12),
              const _FeatureTile(
                icon: Icons.swap_horiz_rounded,
                title: 'Conversión automática y validación física',
                subtitle:
                    'Escala Kelvin garantizada, unidades compatibles y control de dominio físico.',
              ),
              const SizedBox(height: 12),
              const _FeatureTile(
                icon: Icons.format_list_numbered_rounded,
                title: 'Procedimiento dinámico y método numérico',
                subtitle:
                    'Despejes paso a paso y resolución cúbica salvaguardada para gases reales.',
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                key: const Key('welcome_start_button'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.primaryNavy,
                  minimumSize: const Size(double.infinity, 54),
                ),
                onPressed: () {
                  Navigator.of(context).pushReplacementNamed(AppRoutes.home);
                },
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text(
                  'Ingresar al menú de leyes',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Constantes SI 2019 (CODATA) y biblioteca CRC Handbook',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: 12.8,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
