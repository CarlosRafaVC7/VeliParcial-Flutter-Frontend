class Paciente {
  final String pacDni;
  final String pacNombre;
  final String pacApellidoPaterno;
  final String? pacApellidoMaterno;
  final String? pacDireccion;
  final String? pacTelefono;

  Paciente({
    required this.pacDni,
    required this.pacNombre,
    required this.pacApellidoPaterno,
    this.pacApellidoMaterno,
    this.pacDireccion,
    this.pacTelefono,
  });

  String get nombreCompleto => '$pacNombre $pacApellidoPaterno ${pacApellidoMaterno ?? ''}'.trim();

  factory Paciente.fromJson(Map<String, dynamic> json) {
    return Paciente(
      pacDni: json['pacDni'] as String,
      pacNombre: json['pacNombre'] as String,
      pacApellidoPaterno: json['pacApellidoPaterno'] as String,
      pacApellidoMaterno: json['pacApellidoMaterno'] as String?,
      pacDireccion: json['pacDireccion'] as String?,
      pacTelefono: json['pacTelefono'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pacDni': pacDni,
      'pacNombre': pacNombre,
      'pacApellidoPaterno': pacApellidoPaterno,
      if (pacApellidoMaterno != null) 'pacApellidoMaterno': pacApellidoMaterno,
      if (pacDireccion != null) 'pacDireccion': pacDireccion,
      if (pacTelefono != null) 'pacTelefono': pacTelefono,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Paciente &&
          runtimeType == other.runtimeType &&
          pacDni == other.pacDni;

  @override
  int get hashCode => pacDni.hashCode;
}

