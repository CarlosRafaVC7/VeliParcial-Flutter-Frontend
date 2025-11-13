class Medico {
  final int? medCmp;
  final String medNombre;
  final String medApellidos;
  final String espeNombre;

  const Medico({
    this.medCmp,
    required this.medNombre,
    required this.medApellidos,
    required this.espeNombre,
  });

  String get nombreCompleto => 'Dr. $medNombre $medApellidos';

  factory Medico.fromJson(Map<String, dynamic> json) {
    return Medico(
      medCmp: json['medCmp'] as int?,
      medNombre: json['medNombre'] as String,
      medApellidos: json['medApellidos'] as String,
      espeNombre: json['espeNombre'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'medNombre': medNombre,
      'medApellidos': medApellidos,
      'espeNombre': espeNombre,
    };
    if (medCmp != null) {
      map['medCmp'] = medCmp;
    }
    return map;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Medico &&
          runtimeType == other.runtimeType &&
          medCmp == other.medCmp &&
          medNombre == other.medNombre &&
          medApellidos == other.medApellidos;

  @override
  int get hashCode => medCmp.hashCode ^ medNombre.hashCode ^ medApellidos.hashCode;
}

