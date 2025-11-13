import 'package:flutter/foundation.dart';
import '../../domain/entities/historia_clinica.dart';
import '../../data/repositories/historia_clinica_repository.dart';

class HistoriaClinicaProvider extends ChangeNotifier {
  final HistoriaClinicaRepository _repository;

  HistoriaClinicaProvider(this._repository);

  List<HistoriaClinica> _historias = [];
  bool _isLoading = false;
  String? _error;

  List<HistoriaClinica> get historias => _historias;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadHistorias() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _historias = await _repository.getAll();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _historias = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createHistoria(HistoriaClinica historia) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newHistoria = await _repository.create(historia);
      _historias.insert(0, newHistoria);
      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateHistoria(int id, HistoriaClinica historia) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedHistoria = await _repository.update(id, historia);
      final index = _historias.indexWhere((h) => h.histId == id);
      if (index != -1) {
        _historias[index] = updatedHistoria;
      }
      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteHistoria(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.delete(id);
      _historias.removeWhere((h) => h.histId == id);
      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
