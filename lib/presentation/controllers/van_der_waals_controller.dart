import 'package:gas_laws_app/core/converters/physical_units.dart';
import 'package:gas_laws_app/core/converters/unit_converter.dart';
import 'package:gas_laws_app/core/math/number_formatter.dart';
import 'package:gas_laws_app/domain/entities/gas_substance.dart';
import 'package:gas_laws_app/domain/usecases/calculate_van_der_waals_usecase.dart';
import 'package:gas_laws_app/domain/usecases/get_gas_library_usecase.dart';
import 'package:gas_laws_app/presentation/controllers/gas_calculator_controller.dart';
import 'package:gas_laws_app/presentation/controllers/input_parser.dart';

/// Controlador especializado para el módulo de Van der Waals.
///
/// Coordina la biblioteca de gases reales, el modo de constantes manuales,
/// la conversión de unidades de (a, b) y la ejecución del caso de uso numérico.
class VanDerWaalsController extends GasCalculatorController {
  VanDerWaalsController({
    required super.historyUseCase,
    required GetGasLibraryUseCase gasLibraryUseCase,
    required this._vanDerWaalsUseCase,
    this._converter = const UnitConverter(),
  }) : gases = gasLibraryUseCase.execute() {
    _selectedGas = gases.firstWhere(
      (GasSubstance g) => g.id == 'co2',
      orElse: () => gases.first,
    );
  }

  final CalculateVanDerWaalsUseCase _vanDerWaalsUseCase;
  final UnitConverter _converter;
  final List<GasSubstance> gases;

  GasSubstance? _selectedGas;
  GasSubstance? get selectedGas => _selectedGas;

  bool _isManualMode = false;
  bool get isManualMode => _isManualMode;

  VanDerWaalsAUnit _aUnit = VanDerWaalsAUnit.barL2PerMol2;
  VanDerWaalsAUnit get aUnit => _aUnit;

  VanDerWaalsBUnit _bUnit = VanDerWaalsBUnit.literPerMol;
  VanDerWaalsBUnit get bUnit => _bUnit;

  /// Valor actual de la constante `a` del gas seleccionado en la unidad `aUnit`.
  double? get selectedGasAInCurrentUnit {
    final GasSubstance? gas = _selectedGas;
    if (gas == null) return null;
    return _converter.convertVdwA(
      gas.aBarL2PerMol2,
      VanDerWaalsAUnit.barL2PerMol2,
      _aUnit,
    );
  }

  /// Valor actual de la constante `b` del gas seleccionado en la unidad `bUnit`.
  double? get selectedGasBInCurrentUnit {
    final GasSubstance? gas = _selectedGas;
    if (gas == null) return null;
    return _converter.convertVdwB(
      gas.bLPerMol,
      VanDerWaalsBUnit.literPerMol,
      _bUnit,
    );
  }

  void setManualMode(bool manual) {
    if (_isManualMode == manual) return;
    _isManualMode = manual;
    notifyListeners();
  }

  void selectGas(GasSubstance gas) {
    _selectedGas = gas;
    _isManualMode = false;
    notifyListeners();
  }

  void setAUnit(VanDerWaalsAUnit unit) {
    if (_aUnit == unit) return;
    _aUnit = unit;
    notifyListeners();
  }

  void setBUnit(VanDerWaalsBUnit unit) {
    if (_bUnit == unit) return;
    _bUnit = unit;
    notifyListeners();
  }

  Future<void> calculate({
    required String pressureText,
    required PressureUnit pressureUnit,
    required String volumeText,
    required VolumeUnit volumeUnit,
    required String molesText,
    required String temperatureText,
    required TemperatureUnit temperatureUnit,
    required String manualAText,
    required String manualBText,
  }) async {
    await runCalculation(
      executeUseCase: () {
        final double? p = InputParser.parseOptional(pressureText, 'Presión (P)');
        final double? v = InputParser.parseOptional(volumeText, 'Volumen (V)');
        final double? n = InputParser.parseOptional(
          molesText,
          'Cantidad de sustancia (n)',
        );
        final double? t = InputParser.parseOptional(
          temperatureText,
          'Temperatura (T)',
        );

        final double aValue = _isManualMode
            ? InputParser.parseRequired(manualAText, 'Constante a')
            : selectedGasAInCurrentUnit!;
        final double bValue = _isManualMode
            ? InputParser.parseRequired(manualBText, 'Constante b')
            : selectedGasBInCurrentUnit!;

        final String gasLabel = _isManualMode
            ? 'Constantes manuales'
            : _selectedGas!.displayLabel;

        return _vanDerWaalsUseCase.execute(
          VanDerWaalsInput(
            pressure: p,
            pressureUnit: pressureUnit,
            volume: v,
            volumeUnit: volumeUnit,
            moles: n,
            temperature: t,
            temperatureUnit: temperatureUnit,
            a: aValue,
            aUnit: _aUnit,
            b: bValue,
            bUnit: _bUnit,
            gasLabel: gasLabel,
          ),
        );
      },
      buildInputsSummary: () {
        final Map<String, String> summary = <String, String>{
          'Gas': _isManualMode
              ? 'Manual (a=$manualAText ${_aUnit.symbol}, b=$manualBText ${_bUnit.symbol})'
              : '${_selectedGas!.displayLabel} (a=${NumberFormatter.format(selectedGasAInCurrentUnit!)} ${_aUnit.symbol})',
        };
        if (pressureText.trim().isNotEmpty) {
          summary['P'] = '${pressureText.trim()} ${pressureUnit.symbol}';
        }
        if (volumeText.trim().isNotEmpty) {
          summary['V'] = '${volumeText.trim()} ${volumeUnit.symbol}';
        }
        if (molesText.trim().isNotEmpty) {
          summary['n'] = '${molesText.trim()} mol';
        }
        if (temperatureText.trim().isNotEmpty) {
          summary['T'] = '${temperatureText.trim()} ${temperatureUnit.symbol}';
        }
        return summary;
      },
    );
  }
}
