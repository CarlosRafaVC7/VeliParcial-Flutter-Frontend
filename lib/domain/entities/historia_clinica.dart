import 'paciente.dart';
import 'medico.dart';

class HistoriaClinica {
  final int? histId;
  final Paciente paciente;
  final Medico medico;
  final String histFechaAtencion;
  final String histDiagnostico;
  final String? histAnalisis;
  final String? histTratamiento;
  final bool? estado;
  final String? fechaCreacion;
  final String? fechaActualizacion;

  HistoriaClinica({
    this.histId,
    required this.paciente,
    required this.medico,
    required this.histFechaAtencion,
    required this.histDiagnostico,
    this.histAnalisis,
    this.histTratamiento,
    this.estado,
    this.fechaCreacion,
    this.fechaActualizacion,
  });

  factory HistoriaClinica.fromJson(Map<String, dynamic> json) {
    return HistoriaClinica(
      histId: json['histId'] as int?,
      paciente: Paciente.fromJson(json['paciente'] as Map<String, dynamic>),
      medico: Medico.fromJson(json['medico'] as Map<String, dynamic>),
      histFechaAtencion: json['histFechaAtencion'] as String,
      histDiagnostico: json['histDiagnostico'] as String,
      histAnalisis: json['histAnalisis'] as String?,
      histTratamiento: json['histTratamiento'] as String?,
      estado: json['estado'] as bool?,
      fechaCreacion: json['fechaCreacion'] as String?,
      fechaActualizacion: json['fechaActualizacion'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (histId != null) 'histId': histId,
      'paciente': paciente.toJson(),
      'medico': medico.toJson(),
      'histFechaAtencion': histFechaAtencion,
      'histDiagnostico': histDiagnostico,
      if (histAnalisis != null) 'histAnalisis': histAnalisis,
      if (histTratamiento != null) 'histTratamiento': histTratamiento,
      if (estado != null) 'estado': estado,
      if (fechaCreacion != null) 'fechaCreacion': fechaCreacion,
      if (fechaActualizacion != null) 'fechaActualizacion': fechaActualizacion,
    };
  }
}

