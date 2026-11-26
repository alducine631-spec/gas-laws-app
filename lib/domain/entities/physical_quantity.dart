/// Par inmutable de valor numérico con su unidad física tipada.
class PhysicalQuantity<U extends Enum> {
  const PhysicalQuantity({required this.value, required this.unit});

  final double value;
  final U unit;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is PhysicalQuantity<U> &&
            other.value == value &&
            other.unit == unit;
  }

  @override
  int get hashCode => Object.hash(value, unit);

  @override
  String toString() => 'PhysicalQuantity($value, $unit)';
}
