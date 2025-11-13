import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../../domain/entities/medico.dart';

class MedicoRepository {
  final http.Client _client;

  MedicoRepository({http.Client? client}) 
      : _client = client ?? http.Client();

  Future<List<Medico>> getAll() async {
    try {
      final response = await _client.get(
        Uri.parse(ApiConfig.medicosUrl),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(utf8.decode(response.bodyBytes));
        return jsonList.map((json) => Medico.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar médicos: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<Medico> create(Medico medico) async {
    try {
      final response = await _client.post(
        Uri.parse(ApiConfig.medicosUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(medico.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Medico.fromJson(json.decode(utf8.decode(response.bodyBytes)));
      } else {
        throw Exception('Error al crear médico: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}
