import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../../domain/entities/historia_clinica.dart';

class HistoriaClinicaRepository {
  final http.Client _client;

  HistoriaClinicaRepository({http.Client? client}) 
      : _client = client ?? http.Client();

  Future<List<HistoriaClinica>> getAll() async {
    try {
      final response = await _client.get(
        Uri.parse(ApiConfig.historiasClinicasUrl),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(utf8.decode(response.bodyBytes));
        return jsonList.map((json) => HistoriaClinica.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar historias clínicas: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<HistoriaClinica> getById(int id) async {
    try {
      final response = await _client.get(
        Uri.parse('${ApiConfig.historiasClinicasUrl}/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return HistoriaClinica.fromJson(json.decode(utf8.decode(response.bodyBytes)));
      } else if (response.statusCode == 404) {
        throw Exception('Historia clínica no encontrada');
      } else {
        throw Exception('Error al cargar historia clínica: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<HistoriaClinica> create(HistoriaClinica historia) async {
    try {
      final response = await _client.post(
        Uri.parse(ApiConfig.historiasClinicasUrl),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: json.encode(historia.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return HistoriaClinica.fromJson(json.decode(utf8.decode(response.bodyBytes)));
      } else {
        throw Exception('Error al crear historia clínica: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<HistoriaClinica> update(int id, HistoriaClinica historia) async {
    try {
      final response = await _client.put(
        Uri.parse('${ApiConfig.historiasClinicasUrl}/$id'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: json.encode(historia.toJson()),
      );

      if (response.statusCode == 200) {
        return HistoriaClinica.fromJson(json.decode(utf8.decode(response.bodyBytes)));
      } else if (response.statusCode == 404) {
        throw Exception('Historia clínica no encontrada');
      } else {
        throw Exception('Error al actualizar historia clínica: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<void> delete(int id) async {
    try {
      final response = await _client.delete(
        Uri.parse('${ApiConfig.historiasClinicasUrl}/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 204 && response.statusCode != 200) {
        if (response.statusCode == 404) {
          throw Exception('Historia clínica no encontrada');
        } else {
          throw Exception('Error al eliminar historia clínica: ${response.statusCode}');
        }
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}
