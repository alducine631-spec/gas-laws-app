import 'package:flutter/foundation.dart';
import 'package:gas_laws_app/domain/entities/calculation_record.dart';
import 'package:gas_laws_app/domain/usecases/manage_history_usecase.dart';

/// Controlador de la pantalla de historial local de cálculos.
class HistoryController extends ChangeNotifier {
  HistoryController({required this._historyUseCase});

  final ManageHistoryUseCase _historyUseCase;

  List<CalculationRecord> _records = const <CalculationRecord>[];
  List<CalculationRecord> get records => _records;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      _records = await _historyUseCase.loadAll();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteRecord(String id) async {
    await _historyUseCase.remove(id);
    _records = await _historyUseCase.loadAll();
    notifyListeners();
  }

  Future<void> clearAll() async {
    await _historyUseCase.clearAll();
    _records = const <CalculationRecord>[];
    notifyListeners();
  }
}
