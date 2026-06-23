class Gasto {
  final int id;
  final String descripcion;
  final double monto;
  final int grupoId;
  final int pagadoPorId;
  final String pagadoPorNombre;
  final List<int> participantesIds;
  final String? categoria;
  final DateTime? fecha;

  Gasto({
    required this.id,
    required this.descripcion,
    required this.monto,
    required this.grupoId,
    required this.pagadoPorId,
    required this.pagadoPorNombre,
    required this.participantesIds,
    this.categoria,
    this.fecha,
  });

  factory Gasto.fromJson(Map<String, dynamic> json) {
    return Gasto(
      id: json['id'] ?? 0,
      descripcion: json['descripcion'] ?? '',
      monto: ((json['monto'] ?? 0) as num).toDouble(),
      grupoId: json['grupo'] != null ? json['grupo']['id'] : (json['grupoId'] ?? 0),
      pagadoPorId: json['pagadoPor'] != null ? json['pagadoPor']['id'] : (json['pagadoPorId'] ?? 0),
      pagadoPorNombre: json['pagadoPor'] != null ? json['pagadoPor']['nombre'] : (json['pagadoPorNombre'] ?? 'Desconocido'),
      participantesIds: json['participantes'] != null
          ? (json['participantes'] as List).map((p) => p['id'] as int).toList()
          : List<int>.from(json['participantesIds'] ?? []),
      categoria: json['categoria'],
      fecha: json['fecha'] != null ? DateTime.tryParse(json['fecha']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'descripcion': descripcion,
      'monto': monto,
      'grupoId': grupoId,
      'pagadoPorId': pagadoPorId,
      'pagadoPorNombre': pagadoPorNombre,
      'participantesIds': participantesIds,
      'categoria': categoria,
      'fecha': fecha?.toIso8601String(),
    };
  }
}
