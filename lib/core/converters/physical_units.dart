/// Unidades físicas soportadas por la aplicación.
library;

enum PressureUnit {
  pa(symbol: 'Pa', label: 'Pascal (Pa)'),
  kPa(symbol: 'kPa', label: 'Kilopascal (kPa)'),
  atm(symbol: 'atm', label: 'Atmósfera (atm)'),
  mmHg(symbol: 'mmHg', label: 'Milímetros de mercurio (mmHg)'),
  bar(symbol: 'bar', label: 'Bar (bar)');

  const PressureUnit({required this.symbol, required this.label});

  final String symbol;
  final String label;
}

enum VolumeUnit {
  liter(symbol: 'L', label: 'Litro (L)'),
  milliliter(symbol: 'mL', label: 'Mililitro (mL)'),
  cubicMeter(symbol: 'm³', label: 'Metro cúbico (m³)');

  const VolumeUnit({required this.symbol, required this.label});

  final String symbol;
  final String label;
}

enum TemperatureUnit {
  kelvin(symbol: 'K', label: 'Kelvin (K)'),
  celsius(symbol: '°C', label: 'Grados Celsius (°C)');

  const TemperatureUnit({required this.symbol, required this.label});

  final String symbol;
  final String label;
}

enum AmountUnit {
  mol(symbol: 'mol', label: 'Mol (mol)');

  const AmountUnit({required this.symbol, required this.label});

  final String symbol;
  final String label;
}

enum VanDerWaalsAUnit {
  barL2PerMol2(symbol: 'bar·L²/mol²', label: 'bar·L²/mol² (CRC / IUPAC)'),
  atmL2PerMol2(symbol: 'atm·L²/mol²', label: 'atm·L²/mol² (Química general)'),
  paM6PerMol2(symbol: 'Pa·m⁶/mol²', label: 'Pa·m⁶/mol² (SI)');

  const VanDerWaalsAUnit({required this.symbol, required this.label});

  final String symbol;
  final String label;
}

enum VanDerWaalsBUnit {
  literPerMol(symbol: 'L/mol', label: 'L/mol'),
  cubicMeterPerMol(symbol: 'm³/mol', label: 'm³/mol (SI)');

  const VanDerWaalsBUnit({required this.symbol, required this.label});

  final String symbol;
  final String label;
}
