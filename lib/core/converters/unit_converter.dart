import 'package:gas_laws_app/core/constants/physical_constants.dart';
import 'package:gas_laws_app/core/converters/physical_units.dart';

/// Servicio centralizado de conversión de unidades hacia y desde el SI canónico
/// (Pa, m³, K, mol, Pa·m⁶/mol², m³/mol).
///
/// Toda operación matemática debe ejecutar conversiones a través de esta clase
/// antes de aplicar ecuaciones físicas para evitar mezclar unidades incompatibles.
class UnitConverter {
  const UnitConverter();

  double pressureToSi(double value, PressureUnit unit) {
    return value * _pressureFactorToPa(unit);
  }

  double pressureFromSi(double pascals, PressureUnit targetUnit) {
    return pascals / _pressureFactorToPa(targetUnit);
  }

  double convertPressure(double value, PressureUnit from, PressureUnit to) {
    if (from == to) return value;
    return pressureFromSi(pressureToSi(value, from), to);
  }

  double volumeToSi(double value, VolumeUnit unit) {
    return value * _volumeFactorToM3(unit);
  }

  double volumeFromSi(double cubicMeters, VolumeUnit targetUnit) {
    return cubicMeters / _volumeFactorToM3(targetUnit);
  }

  double convertVolume(double value, VolumeUnit from, VolumeUnit to) {
    if (from == to) return value;
    return volumeFromSi(volumeToSi(value, from), to);
  }

  /// Convierte siempre la temperatura a escala absoluta en Kelvin (K).
  double temperatureToKelvin(double value, TemperatureUnit unit) {
    return switch (unit) {
      TemperatureUnit.kelvin => value,
      TemperatureUnit.celsius => value + PhysicalConstants.kelvinOffset,
    };
  }

  double temperatureFromKelvin(double kelvin, TemperatureUnit targetUnit) {
    return switch (targetUnit) {
      TemperatureUnit.kelvin => kelvin,
      TemperatureUnit.celsius => kelvin - PhysicalConstants.kelvinOffset,
    };
  }

  double convertTemperature(
    double value,
    TemperatureUnit from,
    TemperatureUnit to,
  ) {
    if (from == to) return value;
    return temperatureFromKelvin(temperatureToKelvin(value, from), to);
  }

  double amountToSi(double value, AmountUnit unit) {
    return switch (unit) {
      AmountUnit.mol => value,
    };
  }

  double amountFromSi(double moles, AmountUnit targetUnit) {
    return switch (targetUnit) {
      AmountUnit.mol => moles,
    };
  }

  double vdwAToSi(double value, VanDerWaalsAUnit unit) {
    return value * _vdwAFactorToSi(unit);
  }

  double vdwAFromSi(double paM6PerMol2, VanDerWaalsAUnit targetUnit) {
    return paM6PerMol2 / _vdwAFactorToSi(targetUnit);
  }

  double convertVdwA(
    double value,
    VanDerWaalsAUnit from,
    VanDerWaalsAUnit to,
  ) {
    if (from == to) return value;
    return vdwAFromSi(vdwAToSi(value, from), to);
  }

  double vdwBToSi(double value, VanDerWaalsBUnit unit) {
    return value * _vdwBFactorToSi(unit);
  }

  double vdwBFromSi(double m3PerMol, VanDerWaalsBUnit targetUnit) {
    return m3PerMol / _vdwBFactorToSi(targetUnit);
  }

  double convertVdwB(
    double value,
    VanDerWaalsBUnit from,
    VanDerWaalsBUnit to,
  ) {
    if (from == to) return value;
    return vdwBFromSi(vdwBToSi(value, from), to);
  }

  /// Devuelve el valor exacto de la constante universal R compatible con la
  /// combinación seleccionada de unidades de presión y volumen (por mol·K).
  ({double value, String unitSymbol}) gasConstantFor(
    PressureUnit pressureUnit,
    VolumeUnit volumeUnit,
  ) {
    final double factor =
        _pressureFactorToPa(pressureUnit) * _volumeFactorToM3(volumeUnit);
    final double rCompatible = PhysicalConstants.rSi / factor;
    final String symbol =
        '${pressureUnit.symbol}·${volumeUnit.symbol}/(mol·K)';
    return (value: rCompatible, unitSymbol: symbol);
  }

  double _pressureFactorToPa(PressureUnit unit) {
    return switch (unit) {
      PressureUnit.pa => PhysicalConstants.paPerPa,
      PressureUnit.kPa => PhysicalConstants.paPerKPa,
      PressureUnit.atm => PhysicalConstants.paPerAtm,
      PressureUnit.mmHg => PhysicalConstants.paPerMmHg,
      PressureUnit.bar => PhysicalConstants.paPerBar,
    };
  }

  double _volumeFactorToM3(VolumeUnit unit) {
    return switch (unit) {
      VolumeUnit.cubicMeter => PhysicalConstants.m3PerCubicMeter,
      VolumeUnit.liter => PhysicalConstants.m3PerLiter,
      VolumeUnit.milliliter => PhysicalConstants.m3PerMilliliter,
    };
  }

  double _vdwAFactorToSi(VanDerWaalsAUnit unit) {
    return switch (unit) {
      VanDerWaalsAUnit.barL2PerMol2 => PhysicalConstants.paM6PerMol2PerBarL2,
      VanDerWaalsAUnit.atmL2PerMol2 => PhysicalConstants.paM6PerMol2PerAtmL2,
      VanDerWaalsAUnit.paM6PerMol2 => 1.0,
    };
  }

  double _vdwBFactorToSi(VanDerWaalsBUnit unit) {
    return switch (unit) {
      VanDerWaalsBUnit.literPerMol => PhysicalConstants.m3PerLiter,
      VanDerWaalsBUnit.cubicMeterPerMol => PhysicalConstants.m3PerCubicMeter,
    };
  }
}
