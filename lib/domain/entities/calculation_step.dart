/// Paso dinámico del procedimiento matemático mostrado al usuario.
class CalculationStep {
  const CalculationStep({
    required this.order,
    required this.title,
    required this.expression,
    required this.explanation,
  });

  final int order;
  final String title;
  final String expression;
  final String explanation;
}
