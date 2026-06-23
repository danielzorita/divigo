class Balance {
  final int id;
  final String deudor;
  final String acreedor;
  final double cantidad;
  final int deudorId;
  final int acreedorId;

  Balance({
    required this.id,
    required this.deudor,
    required this.acreedor,
    required this.cantidad,
    required this.deudorId,
    required this.acreedorId,
  });

  factory Balance.fromJson(Map<String, dynamic> json) {
    return Balance(
      id: json['id'] ?? 0,
      deudor: json['deudorNombre'] ?? json['deudor'] ?? 'Desconocido',
      acreedor: json['acreedorNombre'] ?? json['acreedor'] ?? 'Desconocido',
      cantidad: ((json['monto'] ?? json['cantidad'] ?? 0) as num).toDouble(),
      deudorId: json['deudorId'] ?? 0,
      acreedorId: json['acreedorId'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'deudor': deudor,
      'acreedor': acreedor,
      'cantidad': cantidad,
      'deudorId': deudorId,
      'acreedorId': acreedorId,
    };
  }
}
