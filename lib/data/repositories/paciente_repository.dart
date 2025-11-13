import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../../domain/entities/paciente.dart';

class PacienteRepository {
  final http.Client _client;

  PacienteRepository({http.Client? client}) 
      : _client = client ?? http.Client();

  Future<List<Paciente>> getAll() async {
    try {
      final response = await _client.get(
        Uri.parse(ApiConfig.pacientesUrl),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(utf8.decode(response.bodyBytes));
        return jsonList.map((json) => Paciente.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar pacientes: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<Paciente> create(Paciente paciente) async {
    try {
      final response = await _client.post(
        Uri.parse(ApiConfig.pacientesUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(paciente.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Paciente.fromJson(json.decode(utf8.decode(response.bodyBytes)));
      } else {
        throw Exception('Error al crear paciente: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}
