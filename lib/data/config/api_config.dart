class ApiConfig {
  // Cambia esta URL según tu configuración
  // Para emulador Android: http://10.0.2.2:8080
  // Para dispositivo físico o emulador iOS: http://tu-ip-local:8080
  // Para web o pruebas: http://localhost:8080
  static const String baseUrl = 'http://10.0.2.2:8080';
  static const String apiPath = '/api';
  
  static String get historiasClinicasUrl => '$baseUrl$apiPath/historias-clinicas';
  static String get pacientesUrl => '$baseUrl$apiPath/pacientes';
  static String get medicosUrl => '$baseUrl$apiPath/medicos';
}
