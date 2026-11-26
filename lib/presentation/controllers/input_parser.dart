import 'package:gas_laws_app/core/errors/gas_law_exception.dart';

/// Utilidad de presentación para interpretar campos numéricos de formularios.
///
/// Acepta tanto punto (`.`) como coma (`,`) decimal y rechaza entradas
/// malformadas con `InvalidInputException`.
abstract final class InputParser {
  /// Convierte un texto opcional en `double?`.
  /// Devuelve `null` si el texto está vacío (representa la variable incógnita).
  static double? parseOptional(String rawText, String fieldLabel) {
    final String normalized = rawText.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      return null;
    }

    final double? parsed = double.tryParse(normalized);
    if (parsed == null || parsed.isNaN || parsed.isInfinite) {
      throw InvalidInputException(
        'El valor ingresado en $fieldLabel ("${rawText.trim()}") no es un número válido.',
        technicalDetail: 'Formato numérico inválido en $fieldLabel',
      );
    }
    return parsed;
  }

  /// Convierte un texto obligatorio (por ejemplo constantes a y b) en `double`.
  static double parseRequired(String rawText, String fieldLabel) {
    final double? value = parseOptional(rawText, fieldLabel);
    if (value == null) {
      throw InvalidInputException(
        'Debes ingresar un valor numérico para $fieldLabel.',
      );
    }
    return value;
  }
}
