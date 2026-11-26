import 'dart:math' as math;

import 'package:gas_laws_app/core/constants/physical_constants.dart';
import 'package:gas_laws_app/core/converters/physical_units.dart';
import 'package:gas_laws_app/core/converters/unit_converter.dart';
import 'package:gas_laws_app/core/errors/gas_law_exception.dart';
import 'package:gas_laws_app/core/math/number_formatter.dart';
import 'package:gas_laws_app/core/math/root_finder.dart';
import 'package:gas_laws_app/core/validators/physics_validator.dart';
import 'package:gas_laws_app/domain/entities/calculation_result.dart';
import 'package:gas_laws_app/domain/entities/calculation_step.dart';
import 'package:gas_laws_app/domain/entities/gas_law_type.dart';

/// DTO inmutable de entrada para la ecuación de Van der Waals:
/// (P + a·(n/V)²) · (V − n·b) = n·R·T
class VanDerWaalsInput {
  const VanDerWaalsInput({
    this.pressure,
    this.pressureUnit = PressureUnit.bar,
    this.volume,
    this.volumeUnit = VolumeUnit.liter,
    this.moles,
    this.amountUnit = AmountUnit.mol,
    this.temperature,
    this.temperatureUnit = TemperatureUnit.kelvin,
    required this.a,
    this.aUnit = VanDerWaalsAUnit.barL2PerMol2,
    required this.b,
    this.bUnit = VanDerWaalsBUnit.literPerMol,
    this.gasLabel,
  });

  final double? pressure;
  final PressureUnit pressureUnit;
  final double? volume;
  final VolumeUnit volumeUnit;
  final double? moles;
  final AmountUnit amountUnit;
  final double? temperature;
  final TemperatureUnit temperatureUnit;
  final double a;
  final VanDerWaalsAUnit aUnit;
  final double b;
  final VanDerWaalsBUnit bUnit;
  final String? gasLabel;
}

/// Caso de uso independiente para la ecuación de estado de Van der Waals.
///
/// - Despeje algebraico directo para Presión (P) y Temperatura (T).
/// - Resolución numérica robusta mediante aislamiento de intervalos por
///   derivada + Newton-Raphson salvaguardado con Bisección para Volumen (V)
///   y Cantidad de sustancia (n), en formulación adimensional bien escalada.
class CalculateVanDerWaalsUseCase {
  const CalculateVanDerWaalsUseCase({
    this._converter = const UnitConverter(),
    this._validator = const PhysicsValidator(),
    this._rootFinder = const HybridRootFinder(),
  });

  final UnitConverter _converter;
  final PhysicsValidator _validator;
  final HybridRootFinder _rootFinder;

  CalculationResult execute(VanDerWaalsInput input) {
    final String unknown = _validator.requireExactlyOneUnknown(
      <String, double?>{
        'P': input.pressure,
        'V': input.volume,
        'n': input.moles,
        'T': input.temperature,
      },
    );

    _validator.requireNonNegative(input.a, 'Constante a');
    _validator.requireNonNegative(input.b, 'Constante b');

    final double aSi = _converter.vdwAToSi(input.a, input.aUnit);
    final double bSi = _converter.vdwBToSi(input.b, input.bUnit);

    final double? pSi = input.pressure == null
        ? null
        : _validatePressure(input.pressure!, input.pressureUnit);
    final double? vSi = input.volume == null
        ? null
        : _validateVolume(input.volume!, input.volumeUnit);
    final double? nMol = input.moles == null
        ? null
        : _validateAmount(input.moles!, input.amountUnit);
    final double? tK = input.temperature == null
        ? null
        : _validateTemp(input.temperature!, input.temperatureUnit);

    final Map<String, String> metadata = <String, String>{
      if (input.gasLabel != null && input.gasLabel!.isNotEmpty)
        'Gas': input.gasLabel!,
      'Constante a (SI)': '${NumberFormatter.format(aSi)} Pa·m⁶/mol²',
      'Constante b (SI)': '${NumberFormatter.format(bSi)} m³/mol',
    };

    double? criticalTempK;
    double? criticalPressurePa;
    if (aSi > 0 && bSi > 0) {
      criticalTempK = (8.0 * aSi) / (27.0 * PhysicalConstants.rSi * bSi);
      criticalPressurePa = aSi / (27.0 * bSi * bSi);
      final double pcUser = _converter.pressureFromSi(
        criticalPressurePa,
        input.pressureUnit,
      );
      metadata['Temperatura crítica (Tc)'] =
          '${NumberFormatter.format(criticalTempK)} K '
          '(${NumberFormatter.format(criticalTempK - PhysicalConstants.kelvinOffset)} °C)';
      metadata['Presión crítica (Pc)'] =
          '${NumberFormatter.format(pcUser)} ${input.pressureUnit.symbol}';
    }

    final List<String> conversionLines = <String>[
      if (input.gasLabel != null && input.gasLabel!.isNotEmpty)
        'Sustancia: ${input.gasLabel}',
      'a = ${NumberFormatter.format(input.a)} ${input.aUnit.symbol} '
          '= ${NumberFormatter.format(aSi)} Pa·m⁶/mol²',
      'b = ${NumberFormatter.format(input.b)} ${input.bUnit.symbol} '
          '= ${NumberFormatter.format(bSi)} m³/mol',
      if (input.pressure != null)
        'P = ${NumberFormatter.format(input.pressure!)} ${input.pressureUnit.symbol} '
            '= ${NumberFormatter.format(pSi!)} Pa',
      if (input.volume != null)
        'V = ${NumberFormatter.format(input.volume!)} ${input.volumeUnit.symbol} '
            '= ${NumberFormatter.format(vSi!)} m³',
      if (input.moles != null) 'n = ${NumberFormatter.format(nMol!)} mol',
      if (input.temperature != null)
        input.temperatureUnit == TemperatureUnit.celsius
            ? 'T = ${NumberFormatter.format(input.temperature!)} °C + 273.15 '
                '= ${NumberFormatter.format(tK!)} K'
            : 'T = ${NumberFormatter.format(tK!)} K',
    ];

    final CalculationStep normalizationStep = CalculationStep(
      order: 1,
      title: 'Conversión de parámetros y constantes (a, b) al SI',
      expression: conversionLines.join('\n'),
      explanation:
          'Todas las variables y constantes de Van der Waals se convierten a '
          'unidades del SI (Pa, m³, K, mol) antes de resolver la ecuación.',
    );

    return switch (unknown) {
      'P' => _solvePressure(
        input: input,
        vSi: vSi!,
        nMol: nMol!,
        tK: tK!,
        aSi: aSi,
        bSi: bSi,
        criticalTempK: criticalTempK,
        normalizationStep: normalizationStep,
        metadata: metadata,
      ),
      'T' => _solveTemperature(
        input: input,
        pSi: pSi!,
        vSi: vSi!,
        nMol: nMol!,
        aSi: aSi,
        bSi: bSi,
        criticalTempK: criticalTempK,
        normalizationStep: normalizationStep,
        metadata: metadata,
      ),
      'V' => _solveVolumeNumerically(
        input: input,
        pSi: pSi!,
        nMol: nMol!,
        tK: tK!,
        aSi: aSi,
        bSi: bSi,
        criticalTempK: criticalTempK,
        normalizationStep: normalizationStep,
        metadata: metadata,
      ),
      _ => _solveMolesNumerically(
        input: input,
        pSi: pSi!,
        vSi: vSi!,
        tK: tK!,
        aSi: aSi,
        bSi: bSi,
        criticalTempK: criticalTempK,
        normalizationStep: normalizationStep,
        metadata: metadata,
      ),
    };
  }

  CalculationResult _solvePressure({
    required VanDerWaalsInput input,
    required double vSi,
    required double nMol,
    required double tK,
    required double aSi,
    required double bSi,
    required double? criticalTempK,
    required CalculationStep normalizationStep,
    required Map<String, String> metadata,
  }) {
    _validator.requireVolumeGreaterThanExcluded(
      volumeM3: vSi,
      moles: nMol,
      bSiM3PerMol: bSi,
    );

    final double freeVolume = vSi - nMol * bSi;
    _validator.requireNonZeroDenominator(freeVolume, 'V − n·b');

    final double repulsiveTerm = (nMol * PhysicalConstants.rSi * tK) / freeVolume;
    final double attractiveTerm = aSi * math.pow(nMol / vSi, 2);
    final double pSi = repulsiveTerm - attractiveTerm;
    _validator.requireValidResult(pSi, 'Presión (P)');

    if (pSi <= 0) {
      throw PhysicalDomainException(
        'La ecuación de Van der Waals produce una presión no positiva '
        '(${NumberFormatter.format(_converter.pressureFromSi(pSi, input.pressureUnit))} '
        '${input.pressureUnit.symbol}). Este punto cae en la región inestable '
        'de condensación por debajo de la temperatura crítica y no representa '
        'un estado gaseoso estable.',
        technicalDetail:
            'P_SI = ${NumberFormatter.format(pSi)} Pa; '
            'término repulsivo = ${NumberFormatter.format(repulsiveTerm)} Pa, '
            'corrección atractiva = ${NumberFormatter.format(attractiveTerm)} Pa.',
      );
    }

    final double pTarget = _converter.pressureFromSi(pSi, input.pressureUnit);
    final double pIdealSi = (nMol * PhysicalConstants.rSi * tK) / vSi;
    final double pIdealTarget = _converter.pressureFromSi(
      pIdealSi,
      input.pressureUnit,
    );

    final List<String> warnings = <String>[];
    if (criticalTempK != null && tK < criticalTempK) {
      warnings.add(
        'La temperatura (${NumberFormatter.format(tK)} K) está por debajo de '
        'Tc (${NumberFormatter.format(criticalTempK)} K). Verifica que el '
        'estado no corresponda a la región de coexistencia líquido-vapor.',
      );
    }

    metadata['Comparación gas ideal'] =
        'P_ideal = ${NumberFormatter.format(pIdealTarget)} ${input.pressureUnit.symbol}';
    metadata['Método de resolución'] = 'Despeje algebraico directo';

    final List<CalculationStep> steps = <CalculationStep>[
      normalizationStep,
      const CalculationStep(
        order: 2,
        title: 'Despeje algebraico directo de P',
        expression: 'P = [n·R·T / (V − n·b)] − a·(n / V)²',
        explanation:
            'Al conocerse V, n y T (con V > n·b), la presión se despeja de forma '
            'cerrada sin requerir método iterativo.',
      ),
      CalculationStep(
        order: 3,
        title: 'Evaluación de términos repulsivo y atractivo en SI',
        expression:
            'V − n·b = ${NumberFormatter.format(freeVolume)} m³\n'
            'n·R·T / (V − n·b) = ${NumberFormatter.format(repulsiveTerm)} Pa\n'
            'a·(n / V)² = ${NumberFormatter.format(attractiveTerm)} Pa\n'
            'P = ${NumberFormatter.format(pSi)} Pa',
        explanation:
            'El primer término incorpora la corrección por covolumen excluido (b) '
            'y el segundo descuenta las fuerzas de atracción intermolecular (a).',
      ),
      CalculationStep(
        order: 4,
        title: 'Resultado final en ${input.pressureUnit.symbol}',
        expression:
            'P = ${NumberFormatter.format(pTarget)} ${input.pressureUnit.symbol} '
            '(Gas ideal: ${NumberFormatter.format(pIdealTarget)} ${input.pressureUnit.symbol})',
        explanation:
            'Se convierte el resultado a la unidad solicitada y se contrasta con '
            'la presión del gas ideal para evidenciar la desviación real.',
      ),
    ];

    return CalculationResult(
      lawType: GasLawType.vanDerWaals,
      targetVariable: 'P',
      targetLabel: 'Presión real (P)',
      value: pTarget,
      unitSymbol: input.pressureUnit.symbol,
      siValue: pSi,
      siUnitSymbol: 'Pa',
      steps: steps,
      warnings: warnings,
      metadata: metadata,
    );
  }

  CalculationResult _solveTemperature({
    required VanDerWaalsInput input,
    required double pSi,
    required double vSi,
    required double nMol,
    required double aSi,
    required double bSi,
    required double? criticalTempK,
    required CalculationStep normalizationStep,
    required Map<String, String> metadata,
  }) {
    _validator.requireVolumeGreaterThanExcluded(
      volumeM3: vSi,
      moles: nMol,
      bSiM3PerMol: bSi,
    );

    final double correctedPressure = pSi + aSi * math.pow(nMol / vSi, 2);
    final double freeVolume = vSi - nMol * bSi;
    final double denom = nMol * PhysicalConstants.rSi;
    _validator.requireNonZeroDenominator(denom, 'n · R');

    final double tK = (correctedPressure * freeVolume) / denom;
    _validator.requireValidKelvin(tK, 'Temperatura (T)');

    final double tTarget = _converter.temperatureFromKelvin(
      tK,
      input.temperatureUnit,
    );
    final double tIdealK = (pSi * vSi) / denom;
    final double tIdealTarget = _converter.temperatureFromKelvin(
      tIdealK,
      input.temperatureUnit,
    );

    final List<String> warnings = <String>[];
    if (criticalTempK != null && tK < criticalTempK) {
      warnings.add(
        'La temperatura calculada (${NumberFormatter.format(tK)} K) es menor que '
        'Tc (${NumberFormatter.format(criticalTempK)} K): región subcrítica.',
      );
    }

    metadata['Comparación gas ideal'] =
        'T_ideal = ${NumberFormatter.format(tIdealTarget)} ${input.temperatureUnit.symbol}';
    metadata['Método de resolución'] = 'Despeje algebraico directo';

    final List<CalculationStep> steps = <CalculationStep>[
      normalizationStep,
      const CalculationStep(
        order: 2,
        title: 'Despeje algebraico directo de T',
        expression: 'T = [(P + a·(n/V)²) · (V − n·b)] / (n · R)',
        explanation:
            'La ecuación de Van der Waals es lineal en T, por lo que permite '
            'despeje directo con V > n·b.',
      ),
      CalculationStep(
        order: 3,
        title: 'Evaluación numérica en SI',
        expression:
            'P + a·(n/V)² = ${NumberFormatter.format(correctedPressure)} Pa\n'
            'V − n·b = ${NumberFormatter.format(freeVolume)} m³\n'
            'T = (${NumberFormatter.format(correctedPressure)} · ${NumberFormatter.format(freeVolume)}) '
            '/ (${NumberFormatter.format(nMol)} · ${NumberFormatter.format(PhysicalConstants.rSi, significantDigits: 7)}) '
            '= ${NumberFormatter.format(tK)} K',
        explanation: 'Se verifica que la temperatura absoluta resultante sea > 0 K.',
      ),
      CalculationStep(
        order: 4,
        title: 'Resultado final en ${input.temperatureUnit.symbol}',
        expression:
            'T = ${NumberFormatter.format(tTarget)} ${input.temperatureUnit.symbol} '
            '(Gas ideal: ${NumberFormatter.format(tIdealTarget)} ${input.temperatureUnit.symbol})',
        explanation: input.temperatureUnit == TemperatureUnit.celsius
            ? 'Se convierte de Kelvin a Celsius restando 273.15.'
            : 'Resultado expresado en escala absoluta Kelvin.',
      ),
    ];

    return CalculationResult(
      lawType: GasLawType.vanDerWaals,
      targetVariable: 'T',
      targetLabel: 'Temperatura real (T)',
      value: tTarget,
      unitSymbol: input.temperatureUnit.symbol,
      siValue: tK,
      siUnitSymbol: 'K',
      steps: steps,
      warnings: warnings,
      metadata: metadata,
    );
  }

  CalculationResult _solveVolumeNumerically({
    required VanDerWaalsInput input,
    required double pSi,
    required double nMol,
    required double tK,
    required double aSi,
    required double bSi,
    required double? criticalTempK,
    required CalculationStep normalizationStep,
    required Map<String, String> metadata,
  }) {
    final double vIdealSi = (nMol * PhysicalConstants.rSi * tK) / pSi;
    final double vIdealTarget = _converter.volumeFromSi(
      vIdealSi,
      input.volumeUnit,
    );
    metadata['Comparación gas ideal'] =
        'V_ideal = ${NumberFormatter.format(vIdealTarget)} ${input.volumeUnit.symbol}';

    // Caso degenerado 1: a == 0 (sin atracciones intermoleculares -> solución exacta).
    if (aSi <= PhysicalConstants.zeroThreshold) {
      final double vSi = vIdealSi + nMol * bSi;
      final double vTarget = _converter.volumeFromSi(vSi, input.volumeUnit);
      metadata['Método de resolución'] = bSi == 0
          ? 'Reducción exacta a Gas Ideal (a = 0, b = 0)'
          : 'Solución analítica exacta (a = 0, gas de esferas rígidas)';

      return CalculationResult(
        lawType: GasLawType.vanDerWaals,
        targetVariable: 'V',
        targetLabel: 'Volumen real (V)',
        value: vTarget,
        unitSymbol: input.volumeUnit.symbol,
        siValue: vSi,
        siUnitSymbol: 'm³',
        steps: <CalculationStep>[
          normalizationStep,
          CalculationStep(
            order: 2,
            title: 'Reducción exacta al ser a = 0',
            expression: bSi == 0
                ? 'V = (n · R · T) / P'
                : 'V = (n · R · T) / P + n · b',
            explanation:
                'Al ser nula la constante de atracción a, la ecuación deja de ser '
                'cúbica y admite despeje exacto.',
          ),
          CalculationStep(
            order: 3,
            title: 'Cálculo en SI y conversión a ${input.volumeUnit.symbol}',
            expression:
                'V = ${NumberFormatter.format(vSi)} m³ = '
                '${NumberFormatter.format(vTarget)} ${input.volumeUnit.symbol}',
            explanation: 'Se cumple estrictamente V > n·b.',
          ),
        ],
        metadata: metadata,
      );
    }

    // Caso degenerado 2: a > 0, b == 0 (cuadrática exacta P·V² - nRT·V + a·n² = 0).
    if (bSi <= PhysicalConstants.zeroThreshold) {
      final double bCoeff = -(nMol * PhysicalConstants.rSi * tK);
      final double cCoeff = aSi * nMol * nMol;
      final double disc = bCoeff * bCoeff - 4.0 * pSi * cCoeff;
      if (disc < 0) {
        throw const NumericalConvergenceException(
          'No existe solución real positiva para el volumen V con b = 0 y '
          'los valores de presión y temperatura ingresados (discriminante negativo).',
        );
      }
      final double sqrtDisc = math.sqrt(disc);
      final double vGasSi = (-bCoeff + sqrtDisc) / (2.0 * pSi);
      final double vAltSi = (-bCoeff - sqrtDisc) / (2.0 * pSi);
      final double vTarget = _converter.volumeFromSi(vGasSi, input.volumeUnit);

      final List<String> warnings = <String>[];
      if (vAltSi > 0 && (vGasSi - vAltSi).abs() > 1e-9 * vGasSi) {
        warnings.add(
          'Con b = 0 la ecuación cuadrática presenta dos raíces positivas: '
          'V_gas = ${NumberFormatter.format(vTarget)} ${input.volumeUnit.symbol} '
          'y una raíz menor V₂ = ${NumberFormatter.format(_converter.volumeFromSi(vAltSi, input.volumeUnit))} ${input.volumeUnit.symbol}.',
        );
      }
      metadata['Método de resolución'] = 'Fórmula cuadrática exacta (b = 0)';

      return CalculationResult(
        lawType: GasLawType.vanDerWaals,
        targetVariable: 'V',
        targetLabel: 'Volumen real (V)',
        value: vTarget,
        unitSymbol: input.volumeUnit.symbol,
        siValue: vGasSi,
        siUnitSymbol: 'm³',
        steps: <CalculationStep>[
          normalizationStep,
          const CalculationStep(
            order: 2,
            title: 'Formulación cuadrática (b = 0)',
            expression: 'P·V² − (n·R·T)·V + a·n² = 0',
            explanation:
                'Al ser b = 0, la ecuación se reduce a una cuadrática en V y se '
                'toma la raíz mayor correspondiente a la fase gaseosa.',
          ),
          CalculationStep(
            order: 3,
            title: 'Resultado en ${input.volumeUnit.symbol}',
            expression:
                'V = ${NumberFormatter.format(vGasSi)} m³ = '
                '${NumberFormatter.format(vTarget)} ${input.volumeUnit.symbol}',
            explanation: 'Solución exacta verificada con discriminante ≥ 0.',
          ),
        ],
        warnings: warnings,
        metadata: metadata,
      );
    }

    // Caso cúbico general (a > 0 y b > 0):
    // P·V³ − (P·n·b + n·R·T)·V² + a·n²·V − a·b·n³ = 0, con V > n·b.
    // Escalamiento adimensional u = V / s, donde s = max(n·b, n·R·T / P).
    final double nb = nMol * bSi;
    final double scale = math.max(nb, vIdealSi);
    final double c2 = (nb + vIdealSi) / scale;
    final double c1 = (aSi * nMol * nMol) / (pSi * scale * scale);
    final double c0 = (aSi * bSi * nMol * nMol * nMol) /
        (pSi * scale * scale * scale);

    double f(double u) => ((u - c2) * u + c1) * u - c0;
    double df(double u) => (3.0 * u - 2.0 * c2) * u + c1;

    final double uMin = nb / scale;
    double uMax = math.max(c2 + 1.0, 2.0);
    int guard = 0;
    while (f(uMax) <= 0 && guard < 60) {
      uMax *= 2.0;
      guard++;
    }
    if (f(uMax) <= 0) {
      throw const NumericalConvergenceException(
        'No se pudo acotar superiormente la raíz cúbica de volumen V.',
      );
    }

    // Puntos críticos de F'(u) = 3u² - 2·c2·u + c1 = 0.
    final List<double> criticalPoints = <double>[];
    final double discDeriv = 4.0 * c2 * c2 - 12.0 * c1;
    if (discDeriv >= 0) {
      final double sDisc = math.sqrt(discDeriv);
      criticalPoints.add((2.0 * c2 - sDisc) / 6.0);
      criticalPoints.add((2.0 * c2 + sDisc) / 6.0);
    }

    final List<RootFinderResult> roots = _rootFinder.findAllRootsInDomain(
      f: f,
      df: df,
      domainMin: uMin,
      domainMax: uMax,
      criticalPoints: criticalPoints,
    );

    if (roots.isEmpty) {
      throw const NumericalConvergenceException(
        'No se encontró ninguna raíz física válida para V en el dominio V > n·b.',
      );
    }

    // La raíz mayor corresponde siempre a la fase gaseosa/vapor.
    final RootFinderResult gasRoot = roots.last;
    final double vGasSi = gasRoot.root * scale;
    _validator.requireVolumeGreaterThanExcluded(
      volumeM3: vGasSi,
      moles: nMol,
      bSiM3PerMol: bSi,
    );

    final double relResidual = _verifyVanDerWaalsResidual(
      pSi: pSi,
      vSi: vGasSi,
      nMol: nMol,
      tK: tK,
      aSi: aSi,
      bSi: bSi,
    );

    final double vTarget = _converter.volumeFromSi(vGasSi, input.volumeUnit);

    final List<String> warnings = <String>[];
    if (roots.length > 1) {
      final List<String> formattedRoots = roots
          .map(
            (RootFinderResult r) =>
                '${NumberFormatter.format(_converter.volumeFromSi(r.root * scale, input.volumeUnit))} ${input.volumeUnit.symbol}',
          )
          .toList();
      if (roots.length == 3) {
        warnings.add(
          'Región subcrítica (T < Tc): la ecuación cúbica presenta 3 raíces '
          'reales físicas en V > n·b: fase líquida = ${formattedRoots[0]}, '
          'raíz mecánicamente inestable = ${formattedRoots[1]} y fase gaseosa '
          '(seleccionada) = ${formattedRoots[2]}.',
        );
      } else {
        warnings.add(
          'Se detectaron ${roots.length} raíces reales en V > n·b '
          '(${formattedRoots.join(', ')}); se seleccionó la raíz mayor '
          'correspondiente a la fase gaseosa.',
        );
      }
    } else if (criticalTempK != null && tK < criticalTempK) {
      warnings.add(
        'Temperatura por debajo de Tc (${NumberFormatter.format(criticalTempK)} K). '
        'Para la presión indicada existe una única raíz real en V > n·b.',
      );
    }

    metadata['Método de resolución'] =
        'Cúbica adimensional + Newton-Raphson salvaguardado con Bisección';
    metadata['Iteraciones'] = '${gasRoot.iterationsCount}';
    metadata['Residuo relativo'] =
        NumberFormatter.formatScientific(relResidual);

    final String traceSummary = _buildTraceSummary(
      trace: gasRoot.trace,
      variableSymbol: 'V',
      toDisplayValue: (double u) =>
          _converter.volumeFromSi(u * scale, input.volumeUnit),
      unitSymbol: input.volumeUnit.symbol,
    );

    final List<CalculationStep> steps = <CalculationStep>[
      normalizationStep,
      CalculationStep(
        order: 2,
        title: 'Planteamiento de la ecuación cúbica en V (con V > n·b)',
        expression:
            'P·V³ − (P·n·b + n·R·T)·V² + a·n²·V − a·b·n³ = 0\n'
            'Restricción física: V > n·b = ${NumberFormatter.format(_converter.volumeFromSi(nb, input.volumeUnit))} ${input.volumeUnit.symbol}',
        explanation:
            'Al no poderse despejar V de forma elemental, se reescribe la '
            'ecuación como un polinomio cúbico adimensional u = V/s para evitar '
            'errores de escala.',
      ),
      CalculationStep(
        order: 3,
        title: 'Resolución numérica (Newton-Raphson + Bisección)',
        expression:
            'Raíces reales halladas en (n·b, ∞): ${roots.length}\n'
            'Iteraciones (fase gaseosa): ${gasRoot.iterationsCount}\n'
            'Residuo relativo |(P + a(n/V)²)(V − nb) − nRT| / (nRT) = '
            '${NumberFormatter.formatScientific(relResidual)}\n'
            '$traceSummary',
        explanation:
            'Se aíslan todos los intervalos monótonos mediante los ceros de la '
            'derivada F\'(u) = 0 y se refina con Newton-Raphson salvaguardado '
            'por Bisección hasta tolerancia ≤ 10⁻¹².',
      ),
      CalculationStep(
        order: 4,
        title: 'Resultado final en ${input.volumeUnit.symbol}',
        expression:
            'V = ${NumberFormatter.format(vTarget)} ${input.volumeUnit.symbol} '
            '(Gas ideal: ${NumberFormatter.format(vIdealTarget)} ${input.volumeUnit.symbol})',
        explanation:
            'Valor verificado directamente en la ecuación original de Van der Waals.',
      ),
    ];

    return CalculationResult(
      lawType: GasLawType.vanDerWaals,
      targetVariable: 'V',
      targetLabel: 'Volumen real (V)',
      value: vTarget,
      unitSymbol: input.volumeUnit.symbol,
      siValue: vGasSi,
      siUnitSymbol: 'm³',
      steps: steps,
      warnings: warnings,
      metadata: metadata,
    );
  }

  CalculationResult _solveMolesNumerically({
    required VanDerWaalsInput input,
    required double pSi,
    required double vSi,
    required double tK,
    required double aSi,
    required double bSi,
    required double? criticalTempK,
    required CalculationStep normalizationStep,
    required Map<String, String> metadata,
  }) {
    final double nIdeal = (pSi * vSi) / (PhysicalConstants.rSi * tK);
    metadata['Comparación gas ideal'] =
        'n_ideal = ${NumberFormatter.format(nIdeal)} mol';

    // Caso degenerado 1: a == 0 (lineal exacto en n).
    if (aSi <= PhysicalConstants.zeroThreshold) {
      final double denom = pSi * bSi + PhysicalConstants.rSi * tK;
      _validator.requireNonZeroDenominator(denom, 'P·b + R·T');
      final double nMol = (pSi * vSi) / denom;
      metadata['Método de resolución'] = bSi == 0
          ? 'Reducción exacta a Gas Ideal (a = 0, b = 0)'
          : 'Despeje lineal exacto (a = 0)';

      return CalculationResult(
        lawType: GasLawType.vanDerWaals,
        targetVariable: 'n',
        targetLabel: 'Cantidad de sustancia (n)',
        value: nMol,
        unitSymbol: input.amountUnit.symbol,
        siValue: nMol,
        siUnitSymbol: 'mol',
        steps: <CalculationStep>[
          normalizationStep,
          CalculationStep(
            order: 2,
            title: 'Despeje exacto al ser a = 0',
            expression: bSi == 0
                ? 'n = (P · V) / (R · T)'
                : 'n = (P · V) / (P · b + R · T)',
            explanation: 'Sin término cuadrático a, n se despeja directamente.',
          ),
          CalculationStep(
            order: 3,
            title: 'Resultado final en mol',
            expression: 'n = ${NumberFormatter.format(nMol)} mol',
            explanation: 'Cálculo exacto en SI.',
          ),
        ],
        metadata: metadata,
      );
    }

    // Caso degenerado 2: a > 0, b == 0 (cuadrática exacta (a/V)·n² - R·T·n + P·V = 0).
    if (bSi <= PhysicalConstants.zeroThreshold) {
      final double aCoeff = aSi / vSi;
      final double bCoeff = -(PhysicalConstants.rSi * tK);
      final double cCoeff = pSi * vSi;
      final double disc = bCoeff * bCoeff - 4.0 * aCoeff * cCoeff;
      if (disc < 0) {
        throw const NumericalConvergenceException(
          'No existe una cantidad real de sustancia n que satisfaga la '
          'ecuación con b = 0 para la presión y temperatura especificadas.',
        );
      }
      final double sqrtDisc = math.sqrt(disc);
      final double nGas = (-bCoeff - sqrtDisc) / (2.0 * aCoeff);
      final double nHigh = (-bCoeff + sqrtDisc) / (2.0 * aCoeff);

      final List<String> warnings = <String>[];
      if ((nHigh - nGas).abs() > 1e-9 * nGas) {
        warnings.add(
          'Con b = 0 existen dos raíces positivas para n: se seleccionó la '
          'menor densidad (fase gaseosa) n = ${NumberFormatter.format(nGas)} mol '
          '(raíz alternativa: ${NumberFormatter.format(nHigh)} mol).',
        );
      }
      metadata['Método de resolución'] = 'Fórmula cuadrática exacta (b = 0)';

      return CalculationResult(
        lawType: GasLawType.vanDerWaals,
        targetVariable: 'n',
        targetLabel: 'Cantidad de sustancia (n)',
        value: nGas,
        unitSymbol: input.amountUnit.symbol,
        siValue: nGas,
        siUnitSymbol: 'mol',
        steps: <CalculationStep>[
          normalizationStep,
          const CalculationStep(
            order: 2,
            title: 'Formulación cuadrática en n (b = 0)',
            expression: '(a / V)·n² − (R · T)·n + P · V = 0',
            explanation:
                'Con b = 0 la ecuación es cuadrática en n; la raíz menor '
                'converge continuamente al límite del gas ideal.',
          ),
          CalculationStep(
            order: 3,
            title: 'Resultado final en mol',
            expression: 'n = ${NumberFormatter.format(nGas)} mol',
            explanation: 'Solución exacta verificada.',
          ),
        ],
        warnings: warnings,
        metadata: metadata,
      );
    }

    // Caso cúbico general (a > 0, b > 0):
    // Fracción de empaquetamiento adimensional y = n·b / V ∈ (0, 1).
    // G(y) = [y³ − y² + α·y − β] / M = 0, con:
    // α = (P·b² + b·R·T) / a,  β = P·b² / a,  M = 1 + α + β.
    // G(0) = -β/M < 0 y G(1) = (b·R·T/a)/M > 0 => raíz garantizada en (0, 1).
    final double nMax = vSi / bSi;
    final double alpha = (pSi * bSi * bSi + bSi * PhysicalConstants.rSi * tK) / aSi;
    final double beta = (pSi * bSi * bSi) / aSi;
    final double norm = 1.0 + alpha + beta;

    double g(double y) => (((y - 1.0) * y + alpha) * y - beta) / norm;
    double dg(double y) => ((3.0 * y - 2.0) * y + alpha) / norm;

    final List<double> criticalPoints = <double>[];
    final double discDeriv = 4.0 - 12.0 * alpha;
    if (discDeriv >= 0) {
      final double sDisc = math.sqrt(discDeriv);
      criticalPoints.add((2.0 - sDisc) / 6.0);
      criticalPoints.add((2.0 + sDisc) / 6.0);
    }

    final List<RootFinderResult> roots = _rootFinder.findAllRootsInDomain(
      f: g,
      df: dg,
      domainMin: 0.0,
      domainMax: 1.0,
      criticalPoints: criticalPoints,
    );

    if (roots.isEmpty) {
      throw const NumericalConvergenceException(
        'No se encontró una raíz numérica válida para n en el dominio físico 0 < n < V/b.',
      );
    }

    // La raíz más pequeña en y = nb/V corresponde a la menor densidad (fase gaseosa).
    final RootFinderResult gasRoot = roots.first;
    final double nMol = gasRoot.root * nMax;
    _validator.requireVolumeGreaterThanExcluded(
      volumeM3: vSi,
      moles: nMol,
      bSiM3PerMol: bSi,
    );

    final double relResidual = _verifyVanDerWaalsResidual(
      pSi: pSi,
      vSi: vSi,
      nMol: nMol,
      tK: tK,
      aSi: aSi,
      bSi: bSi,
    );

    final List<String> warnings = <String>[];
    if (roots.length > 1) {
      final List<String> formattedRoots = roots
          .map((RootFinderResult r) => '${NumberFormatter.format(r.root * nMax)} mol')
          .toList();
      if (roots.length == 3) {
        warnings.add(
          'Región subcrítica (T < Tc): existen 3 soluciones físicas en '
          '0 < n < V/b: fase gaseosa (seleccionada) = ${formattedRoots[0]}, '
          'raíz inestable = ${formattedRoots[1]} y fase líquida densa = ${formattedRoots[2]}.',
        );
      } else {
        warnings.add(
          'Se detectaron ${roots.length} raíces físicas en 0 < n < V/b '
          '(${formattedRoots.join(', ')}); se seleccionó la raíz de fase gaseosa.',
        );
      }
    } else if (criticalTempK != null && tK < criticalTempK) {
      warnings.add(
        'Temperatura por debajo de Tc (${NumberFormatter.format(criticalTempK)} K). '
        'Para el volumen y presión dados existe una única solución en 0 < n < V/b.',
      );
    }

    metadata['Método de resolución'] =
        'Cúbica adimensional y = n·b/V + Newton-Raphson salvaguardado con Bisección';
    metadata['Iteraciones'] = '${gasRoot.iterationsCount}';
    metadata['Residuo relativo'] =
        NumberFormatter.formatScientific(relResidual);

    final String traceSummary = _buildTraceSummary(
      trace: gasRoot.trace,
      variableSymbol: 'n',
      toDisplayValue: (double y) => y * nMax,
      unitSymbol: 'mol',
    );

    final List<CalculationStep> steps = <CalculationStep>[
      normalizationStep,
      CalculationStep(
        order: 2,
        title: 'Planteamiento de la ecuación cúbica en n (0 < n < V/b)',
        expression:
            'a·b·n³ − a·V·n² + V²·(P·b + R·T)·n − P·V³ = 0\n'
            'Límite físico por covolumen: n < V/b = ${NumberFormatter.format(nMax)} mol',
        explanation:
            'Se introduce la fracción de empaquetamiento adimensional y = n·b/V ∈ (0, 1), '
            'donde el Teorema de Bolzano garantiza cambio de signo (G(0) < 0 y G(1) > 0).',
      ),
      CalculationStep(
        order: 3,
        title: 'Resolución numérica (Newton-Raphson + Bisección)',
        expression:
            'Raíces físicas en (0, V/b): ${roots.length}\n'
            'Iteraciones (fase gaseosa): ${gasRoot.iterationsCount}\n'
            'Residuo relativo = ${NumberFormatter.formatScientific(relResidual)}\n'
            '$traceSummary',
        explanation:
            'Se aíslan intervalos monótonos con los ceros de G\'(y) = 0 y se '
            'converge mediante el método híbrido hasta tolerancia ≤ 10⁻¹².',
      ),
      CalculationStep(
        order: 4,
        title: 'Resultado final en mol',
        expression:
            'n = ${NumberFormatter.format(nMol)} mol '
            '(Gas ideal: ${NumberFormatter.format(nIdeal)} mol)',
        explanation:
            'Cantidad de sustancia verificada directamente en la ecuación de Van der Waals.',
      ),
    ];

    return CalculationResult(
      lawType: GasLawType.vanDerWaals,
      targetVariable: 'n',
      targetLabel: 'Cantidad de sustancia (n)',
      value: nMol,
      unitSymbol: input.amountUnit.symbol,
      siValue: nMol,
      siUnitSymbol: 'mol',
      steps: steps,
      warnings: warnings,
      metadata: metadata,
    );
  }

  double _verifyVanDerWaalsResidual({
    required double pSi,
    required double vSi,
    required double nMol,
    required double tK,
    required double aSi,
    required double bSi,
  }) {
    final double lhs =
        (pSi + aSi * math.pow(nMol / vSi, 2)) * (vSi - nMol * bSi);
    final double rhs = nMol * PhysicalConstants.rSi * tK;
    final double relErr = (lhs - rhs).abs() / math.max(1.0, rhs.abs());
    if (!relErr.isFinite || relErr > 1e-6) {
      throw NumericalConvergenceException(
        'La solución numérica obtenida no satisface la precisión requerida '
        'en la ecuación de Van der Waals.',
        technicalDetail: 'Residuo relativo = $relErr',
      );
    }
    return relErr;
  }

  String _buildTraceSummary({
    required List<NumericalIteration> trace,
    required String variableSymbol,
    required double Function(double rawX) toDisplayValue,
    required String unitSymbol,
  }) {
    if (trace.isEmpty) return '';
    final List<NumericalIteration> sample = trace.length <= 5
        ? trace
        : <NumericalIteration>[
            trace[0],
            trace[1],
            trace[trace.length - 2],
            trace[trace.length - 1],
          ];
    final List<String> lines = <String>[
      for (final NumericalIteration it in sample)
        '  Iter ${it.iteration} (${it.methodUsed}): '
            '$variableSymbol ≈ ${NumberFormatter.format(toDisplayValue(it.x))} $unitSymbol '
            '(|f| = ${NumberFormatter.formatScientific(it.fx.abs(), significantDigits: 2)})',
    ];
    if (trace.length > 5) {
      lines.insert(2, '  ... (${trace.length - 4} iteraciones intermedias)');
    }
    return lines.join('\n');
  }

  double _validatePressure(double value, PressureUnit unit) {
    _validator.requireStrictlyPositive(value, 'Presión (P)');
    return _converter.pressureToSi(value, unit);
  }

  double _validateVolume(double value, VolumeUnit unit) {
    _validator.requireStrictlyPositive(value, 'Volumen (V)');
    return _converter.volumeToSi(value, unit);
  }

  double _validateAmount(double value, AmountUnit unit) {
    _validator.requireStrictlyPositive(value, 'Cantidad de sustancia (n)');
    return _converter.amountToSi(value, unit);
  }

  double _validateTemp(double value, TemperatureUnit unit) {
    _validator.requireFinite(value, 'Temperatura (T)');
    final double kelvin = _converter.temperatureToKelvin(value, unit);
    _validator.requireValidKelvin(kelvin, 'Temperatura (T)');
    return kelvin;
  }
}
