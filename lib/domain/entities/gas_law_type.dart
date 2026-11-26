/// Catálogo de los seis módulos termodinámicos implementados en la aplicación.
enum GasLawType {
  boyle(
    id: 'boyle',
    title: 'Ley de Boyle',
    subtitle: 'Proceso isotérmico (T y n constantes)',
    formulaText: 'P₁ · V₁ = P₂ · V₂',
    shortDescription:
        'A temperatura constante, la presión y el volumen de una cantidad fija '
        'de gas son inversamente proporcionales.',
  ),
  charles(
    id: 'charles',
    title: 'Ley de Charles',
    subtitle: 'Proceso isobárico (P y n constantes)',
    formulaText: 'V₁ / T₁ = V₂ / T₂',
    shortDescription:
        'A presión constante, el volumen de un gas es directamente proporcional '
        'a su temperatura absoluta en Kelvin.',
  ),
  gayLussac(
    id: 'gay_lussac',
    title: 'Ley de Gay-Lussac',
    subtitle: 'Proceso isocórico (V y n constantes)',
    formulaText: 'P₁ / T₁ = P₂ / T₂',
    shortDescription:
        'A volumen constante, la presión de un gas es directamente proporcional '
        'a su temperatura absoluta en Kelvin.',
  ),
  combined(
    id: 'combined',
    title: 'Ley Combinada',
    subtitle: 'Relación simultánea P, V y T (n constante)',
    formulaText: '(P₁ · V₁) / T₁ = (P₂ · V₂) / T₂',
    shortDescription:
        'Integra las leyes de Boyle, Charles y Gay-Lussac para relacionar '
        'estados inicial y final con cantidad de sustancia fija.',
  ),
  idealGas(
    id: 'ideal_gas',
    title: 'Ley de los Gases Ideales',
    subtitle: 'Ecuación de estado ideal',
    formulaText: 'P · V = n · R · T',
    shortDescription:
        'Relaciona presión, volumen, moles y temperatura absoluta mediante la '
        'constante universal R compatible con las unidades seleccionadas.',
  ),
  vanDerWaals(
    id: 'van_der_waals',
    title: 'Ecuación de Van der Waals',
    subtitle: 'Modelo de gases reales (a, b)',
    formulaText: '(P + a·(n/V)²) · (V − n·b) = n · R · T',
    shortDescription:
        'Corrige el modelo ideal considerando fuerzas intermoleculares (a) y '
        'el volumen molecular excluido (b), resolviendo V y n numéricamente.',
  );

  const GasLawType({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.formulaText,
    required this.shortDescription,
  });

  final String id;
  final String title;
  final String subtitle;
  final String formulaText;
  final String shortDescription;

  static GasLawType fromId(String id) {
    return GasLawType.values.firstWhere(
      (GasLawType type) => type.id == id,
      orElse: () => GasLawType.idealGas,
    );
  }
}
