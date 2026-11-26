/// Constantes físicas y factores exactos de conversión (SI 2019 / CODATA).
///
/// Todas las operaciones internas del motor matemático se realizan en el
/// Sistema Internacional canónico:
/// - Presión: Pa
/// - Volumen: m³
/// - Temperatura: K
/// - Cantidad de sustancia: mol
abstract final class PhysicalConstants {
  /// Constante universal de los gases ideales en SI:
  /// R = N_A * k_B = 8.31446261815324 J/(mol·K) = Pa·m³/(mol·K) (exacto SI 2019).
  static const double rSi = 8.31446261815324;

  /// Desplazamiento exacto entre Celsius y Kelvin (T[K] = T[°C] + 273.15).
  static const double kelvinOffset = 273.15;

  /// Factores exactos de presión hacia Pascales (Pa).
  static const double paPerPa = 1.0;
  static const double paPerKPa = 1000.0;
  static const double paPerBar = 100000.0;
  static const double paPerAtm = 101325.0;

  /// Definición estándar de Torr / mmHg convencional (1 atm = 760 mmHg exactos).
  static const double paPerMmHg = 101325.0 / 760.0;

  /// Factores exactos de volumen hacia metros cúbicos (m³).
  static const double m3PerCubicMeter = 1.0;
  static const double m3PerLiter = 1e-3;
  static const double m3PerMilliliter = 1e-6;

  /// Factores exactos de constantes de Van der Waals hacia SI.
  /// 1 bar·L²/mol² = 10^5 Pa * (10^-3 m³)² / mol² = 0.1 Pa·m⁶/mol².
  static const double paM6PerMol2PerBarL2 = 0.1;

  /// 1 atm·L²/mol² = 101325 Pa * (10^-3 m³)² / mol² = 0.101325 Pa·m⁶/mol².
  static const double paM6PerMol2PerAtmL2 = 0.101325;

  /// Constantes R equivalentes en sistemas de unidades comunes (mol·K).
  static const double rLAtm = rSi / (paPerAtm * m3PerLiter);
  static const double rLBar = rSi / (paPerBar * m3PerLiter);
  static const double rLKPa = rSi / (paPerKPa * m3PerLiter);
  static const double rLMmHg = rSi / (paPerMmHg * m3PerLiter);

  /// Tolerancias del motor numérico.
  static const double numericalTolerance = 1e-12;
  static const double zeroThreshold = 1e-15;
  static const int maxNumericalIterations = 100;
}
