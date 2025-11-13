import 'package:flutter/foundation.dart';
import '../../domain/entities/paciente.dart';
import '../../data/repositories/paciente_repository.dart';

class PacienteProvider extends ChangeNotifier {
  final PacienteRepository _repository;

  PacienteProvider(this._repository);

  List<Paciente> _pacientes = [];
  bool _isLoading = false;
  String? _error;

  List<Paciente> get pacientes => _pacientes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadPacientes() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _pacientes = await _repository.getAll();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _pacientes = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createPaciente(Paciente paciente) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newPaciente = await _repository.create(paciente);
      _pacientes.add(newPaciente);
      _error = null;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
