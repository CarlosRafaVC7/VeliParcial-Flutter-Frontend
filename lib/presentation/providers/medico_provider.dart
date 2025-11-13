import 'package:flutter/foundation.dart';
import '../../domain/entities/medico.dart';
import '../../data/repositories/medico_repository.dart';

class MedicoProvider extends ChangeNotifier {
  final MedicoRepository _repository;

  MedicoProvider(this._repository);

  List<Medico> _medicos = [];
  bool _isLoading = false;
  String? _error;

  List<Medico> get medicos => _medicos;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadMedicos() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _medicos = await _repository.getAll();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _medicos = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Medico?> createMedico(Medico medico) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newMedico = await _repository.create(medico);
      _medicos.add(newMedico);
      _error = null;
      return newMedico;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
