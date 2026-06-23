import 'usuario.dart';

class Grupo {
  final int id;
  final String nombre;
  final List<Usuario>? participantes;

  Grupo({
    required this.id,
    required this.nombre,
    this.participantes,
  });

  factory Grupo.fromJson(Map<String, dynamic> json) {
    return Grupo(
      id: json['id'],
      nombre: json['nombre'],
      participantes: json['participantes'] != null
          ? (json['participantes'] as List).map((i) => Usuario.fromJson(i)).toList()
          : null,
    );
  }
}
