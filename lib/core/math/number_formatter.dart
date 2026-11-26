import 'dart:math' as math;

/// Utilidad de formateo numérico limpio para resultados y pasos dinámicos.
///
/// Evita ruido visual de punto flotante IEEE 754 (por ejemplo,
/// `298.15000000000003`) y usa notación científica para magnitudes extremas.
abstract final class NumberFormatter {
  static String format(double value, {int significantDigits = 6}) {
    if (value.isNaN) return 'NaN';
    if (value.isInfinite) return value.isNegative ? '-∞' : '∞';
    if (value.abs() < 1e-15) return '0';

    final double absValue = value.abs();
    if (absValue >= 1e6 || absValue < 1e-4) {
      return _formatScientific(value, significantDigits: significantDigits);
    }

    // Calcular decimales necesarios para preservar `significantDigits` cifras.
    final int magnitude = (math.log(absValue) / math.ln10).floor();
    final int decimals = math.max(0, significantDigits - 1 - magnitude);
    final int clampedDecimals = math.min(decimals, 8);

    final String fixed = value.toStringAsFixed(clampedDecimals);
    return _trimTrailingZeros(fixed);
  }

  static String formatScientific(double value, {int significantDigits = 4}) {
    if (value.isNaN) return 'NaN';
    if (value.isInfinite) return value.isNegative ? '-∞' : '∞';
    if (value.abs() < 1e-30) return '0';
    return _formatScientific(value, significantDigits: significantDigits);
  }

  static String _formatScientific(
    double value, {
    required int significantDigits,
  }) {
    final int fractionDigits = math.max(1, significantDigits - 1);
    final String raw = value.toStringAsExponential(fractionDigits);
    final List<String> parts = raw.split('e');
    final String mantissa = _trimTrailingZeros(parts[0]);
    final int exponent = int.parse(parts[1]);
    return '$mantissa × 10^$exponent';
  }

  static String _trimTrailingZeros(String input) {
    if (!input.contains('.')) {
      return input == '-0' ? '0' : input;
    }
    String result = input.replaceFirst(RegExp(r'0+$'), '');
    if (result.endsWith('.')) {
      result = result.substring(0, result.length - 1);
    }
    return result == '-0' ? '0' : result;
  }
}
