import 'dart:math' as math;

import 'package:gas_laws_app/core/constants/physical_constants.dart';
import 'package:gas_laws_app/core/errors/gas_law_exception.dart';

/// Registro inmutable de una iteración del método numérico.
class NumericalIteration {
  const NumericalIteration({
    required this.iteration,
    required this.x,
    required this.fx,
    required this.stepSize,
    required this.methodUsed,
  });

  final int iteration;
  final double x;
  final double fx;
  final double stepSize;
  final String methodUsed;
}

/// Resultado inmutable de una búsqueda de raíz numérica.
class RootFinderResult {
  const RootFinderResult({
    required this.root,
    required this.residual,
    required this.iterationsCount,
    required this.converged,
    required this.bracketLower,
    required this.bracketUpper,
    required this.trace,
  });

  final double root;
  final double residual;
  final int iterationsCount;
  final bool converged;
  final double bracketLower;
  final double bracketUpper;
  final List<NumericalIteration> trace;
}

/// Solucionador numérico híbrido: Newton-Raphson salvaguardado con Bisección.
///
/// Combina la convergencia cuadrática de Newton-Raphson con la garantía de
/// convergencia global del método de Bisección dentro de intervalos acotados.
class HybridRootFinder {
  const HybridRootFinder();

  /// Encuentra una raíz real de `f(x) = 0` dentro del intervalo `[lower, upper]`
  /// donde existe cambio de signo `f(lower) * f(upper) <= 0`.
  RootFinderResult findRootInBracket({
    required double Function(double x) f,
    required double Function(double x) df,
    required double lower,
    required double upper,
    double? initialGuess,
    double tolerance = PhysicalConstants.numericalTolerance,
    int maxIterations = PhysicalConstants.maxNumericalIterations,
  }) {
    if (lower.isNaN || upper.isNaN || lower.isInfinite || upper.isInfinite) {
      throw const NumericalConvergenceException(
        'El intervalo de búsqueda numérica contiene valores no finitos.',
      );
    }
    if (lower >= upper) {
      throw NumericalConvergenceException(
        'El intervalo de búsqueda es inválido ($lower >= $upper).',
      );
    }

    double a = lower;
    double b = upper;
    double fa = f(a);
    double fb = f(b);

    if (fa.isNaN || fb.isNaN || fa.isInfinite || fb.isInfinite) {
      throw const NumericalConvergenceException(
        'La función objetivo produjo un valor no finito en los extremos del intervalo.',
      );
    }

    if (fa.abs() <= tolerance) {
      return RootFinderResult(
        root: a,
        residual: fa.abs(),
        iterationsCount: 0,
        converged: true,
        bracketLower: lower,
        bracketUpper: upper,
        trace: <NumericalIteration>[
          NumericalIteration(
            iteration: 0,
            x: a,
            fx: fa,
            stepSize: 0,
            methodUsed: 'Extremo exacto',
          ),
        ],
      );
    }

    if (fb.abs() <= tolerance) {
      return RootFinderResult(
        root: b,
        residual: fb.abs(),
        iterationsCount: 0,
        converged: true,
        bracketLower: lower,
        bracketUpper: upper,
        trace: <NumericalIteration>[
          NumericalIteration(
            iteration: 0,
            x: b,
            fx: fb,
            stepSize: 0,
            methodUsed: 'Extremo exacto',
          ),
        ],
      );
    }

    if (fa * fb > 0) {
      throw NumericalConvergenceException(
        'No existe cambio de signo en el intervalo [$lower, $upper].',
        technicalDetail: 'f($lower)=$fa, f($upper)=$fb',
      );
    }

    double x = (initialGuess != null && initialGuess > a && initialGuess < b)
        ? initialGuess
        : 0.5 * (a + b);
    double fx = f(x);
    double previousStep = (b - a).abs();

    final List<NumericalIteration> trace = <NumericalIteration>[];

    for (int iter = 1; iter <= maxIterations; iter++) {
      if (fx.isNaN || fx.isInfinite) {
        throw NumericalConvergenceException(
          'Evaluación numérica inválida en la iteración $iter.',
          technicalDetail: 'x=$x, f(x)=$fx',
        );
      }

      // Actualizar corchete [a, b] preservando el cambio de signo.
      if (fa * fx <= 0) {
        b = x;
        fb = fx;
      } else {
        a = x;
        fa = fx;
      }

      final double scale = math.max(1.0, x.abs());
      final double bracketWidth = (b - a).abs();

      if (fx.abs() <= tolerance && bracketWidth <= tolerance * scale * 1e3 ||
          bracketWidth <= tolerance * scale) {
        trace.add(
          NumericalIteration(
            iteration: iter,
            x: x,
            fx: fx,
            stepSize: bracketWidth,
            methodUsed: 'Convergencia',
          ),
        );
        return RootFinderResult(
          root: x,
          residual: fx.abs(),
          iterationsCount: iter,
          converged: true,
          bracketLower: lower,
          bracketUpper: upper,
          trace: List<NumericalIteration>.unmodifiable(trace),
        );
      }

      final double dfx = df(x);
      double nextX;
      String method;

      // Intentar paso de Newton-Raphson si la derivada es suficientemente estable
      // y el nuevo punto permanece estrictamente dentro de (a, b) reduciendo el paso.
      final bool canTryNewton =
          dfx.isFinite && dfx.abs() > 1e-30 && fx.isFinite;
      if (canTryNewton) {
        final double newtonCandidate = x - fx / dfx;
        final double candidateStep = (newtonCandidate - x).abs();
        final bool insideBracket =
            newtonCandidate > a && newtonCandidate < b;
        final bool rapidDecrease = candidateStep < 0.75 * previousStep;

        if (insideBracket && (rapidDecrease || iter <= 2)) {
          nextX = newtonCandidate;
          method = 'Newton-Raphson';
        } else {
          nextX = 0.5 * (a + b);
          method = 'Bisección';
        }
      } else {
        nextX = 0.5 * (a + b);
        method = 'Bisección';
      }

      final double step = (nextX - x).abs();
      previousStep = step;
      x = nextX;
      fx = f(x);

      trace.add(
        NumericalIteration(
          iteration: iter,
          x: x,
          fx: fx,
          stepSize: step,
          methodUsed: method,
        ),
      );

      if (fx.abs() <= tolerance && step <= tolerance * math.max(1.0, x.abs())) {
        return RootFinderResult(
          root: x,
          residual: fx.abs(),
          iterationsCount: iter,
          converged: true,
          bracketLower: lower,
          bracketUpper: upper,
          trace: List<NumericalIteration>.unmodifiable(trace),
        );
      }
    }

    throw NumericalConvergenceException(
      'El método numérico híbrido (Newton-Raphson + Bisección) no alcanzó '
      'convergencia tras $maxIterations iteraciones.',
      technicalDetail: 'Última aproximación x=$x, residuo |f(x)|=${fx.abs()}',
    );
  }

  /// Aísla todos los subintervalos monótonos usando `criticalPoints` y resuelve
  /// todas las raíces reales presentes en `(domainMin, domainMax)`.
  List<RootFinderResult> findAllRootsInDomain({
    required double Function(double x) f,
    required double Function(double x) df,
    required double domainMin,
    required double domainMax,
    required List<double> criticalPoints,
    double tolerance = PhysicalConstants.numericalTolerance,
    int maxIterations = PhysicalConstants.maxNumericalIterations,
  }) {
    final List<double> validCriticalPoints = criticalPoints
        .where((double c) => c.isFinite && c > domainMin && c < domainMax)
        .toList()
      ..sort();

    final List<double> partition = <double>[
      domainMin,
      ...validCriticalPoints,
      domainMax,
    ];

    final List<RootFinderResult> rawRoots = <RootFinderResult>[];

    // Comprobar raíces tangentes exactas en puntos críticos.
    for (final double c in validCriticalPoints) {
      final double fc = f(c);
      if (fc.isFinite && fc.abs() <= tolerance) {
        rawRoots.add(
          RootFinderResult(
            root: c,
            residual: fc.abs(),
            iterationsCount: 0,
            converged: true,
            bracketLower: c,
            bracketUpper: c,
            trace: <NumericalIteration>[
              NumericalIteration(
                iteration: 0,
                x: c,
                fx: fc,
                stepSize: 0,
                methodUsed: 'Punto crítico (raíz tangente)',
              ),
            ],
          ),
        );
      }
    }

    // Explorar cada subintervalo monótono.
    for (int i = 0; i < partition.length - 1; i++) {
      final double left = partition[i];
      final double right = partition[i + 1];
      if ((right - left).abs() <= tolerance * math.max(1.0, left.abs())) {
        continue;
      }

      final double fLeft = f(left);
      final double fRight = f(right);
      if (!fLeft.isFinite || !fRight.isFinite) continue;

      if (fLeft * fRight < 0) {
        rawRoots.add(
          findRootInBracket(
            f: f,
            df: df,
            lower: left,
            upper: right,
            tolerance: tolerance,
            maxIterations: maxIterations,
          ),
        );
      }
    }

    // Ordenar y deduplicar raíces muy próximas.
    rawRoots.sort(
      (RootFinderResult a, RootFinderResult b) => a.root.compareTo(b.root),
    );

    final List<RootFinderResult> uniqueRoots = <RootFinderResult>[];
    for (final RootFinderResult candidate in rawRoots) {
      final bool isDuplicate = uniqueRoots.any(
        (RootFinderResult existing) =>
            (existing.root - candidate.root).abs() <=
            1e-8 * math.max(1.0, candidate.root.abs()),
      );
      if (!isDuplicate) {
        uniqueRoots.add(candidate);
      }
    }

    return uniqueRoots;
  }
}
