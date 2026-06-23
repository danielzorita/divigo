import 'dart:convert';
import 'package:http/http.dart' as http;
import 'http_client_wrapper.dart';

import '../models/grupo.dart';
import '../models/gasto.dart';
import '../models/balance.dart';

import 'package:flutter/foundation.dart';

class ApiService {
  static String get baseUrl => kIsWeb ? 'http://localhost:8080' : 'http://10.0.2.2:8080';
  static const bool useMockData = false;

  final http.Client _client = AuthHttpClient();

  // DASHBOARD
  Future<Map<String, double>> getDashboard(int usuarioId) async {
    if (useMockData) {
      return {'teDeben': 125.50, 'debes': 40.00};
    }

    try {
      final response = await _client.get(Uri.parse('$baseUrl/api/usuarios/$usuarioId/dashboard'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'teDeben': (data['teDeben'] as num).toDouble(),
          'debes': (data['debes'] as num).toDouble(),
        };
      }

      throw Exception('Error cargando dashboard');
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // USUARIOS
  Future<List<Map<String, dynamic>>> getUsuarios() async {
    try {
      final response = await _client.get(Uri.parse('$baseUrl/api/usuarios?size=100'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['content'] as List;
        return content.map((e) => e as Map<String, dynamic>).toList();
      }
      throw Exception('Error cargando usuarios');
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // GRUPOS
  Future<List<Grupo>> getGrupos() async {
    if (useMockData) {
      return [
        Grupo(id: 1, nombre: 'Viaje a Roma'),
        Grupo(id: 2, nombre: 'Cena de amigos'),
        Grupo(id: 3, nombre: 'Vacaciones de verano'),
      ];
    }

    try {
      final response =
          await _client.get(Uri.parse('$baseUrl/api/grupos'));

      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);
        return data.map((e) => Grupo.fromJson(e)).toList();
      }

      throw Exception('Error cargando grupos');
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<Grupo> createGrupo(String nombre) async {
    if (useMockData) {
      return Grupo(id: DateTime.now().millisecondsSinceEpoch, nombre: nombre);
    }

    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/api/grupos'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'nombre': nombre}),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Grupo.fromJson(jsonDecode(response.body));
      }

      throw Exception('Error creando grupo');
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // GRUPOS
  Future<Grupo> addUsuarioAGrupo(int grupoId, int usuarioId) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/api/grupos/$grupoId/usuarios/$usuarioId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return Grupo.fromJson(jsonDecode(response.body));
      }

      throw Exception('Error añadiendo usuario al grupo');
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // GASTOS
  Future<List<Gasto>> getGastosGrupo(int grupoId) async {
    if (useMockData) {
      return [
        Gasto(
          id: 1,
          descripcion: 'Cena',
          monto: 100,
          grupoId: grupoId,
          pagadoPorId: 1,
          pagadoPorNombre: 'Juan',
          participantesIds: [1, 2, 3],
        ),
        Gasto(
          id: 2,
          descripcion: 'Taxi',
          monto: 30,
          grupoId: grupoId,
          pagadoPorId: 2,
          pagadoPorNombre: 'Dani',
          participantesIds: [1, 2],
        ),
        Gasto(
          id: 3,
          descripcion: 'Hotel',
          monto: 200,
          grupoId: grupoId,
          pagadoPorId: 3,
          pagadoPorNombre: 'Zorita',
          participantesIds: [1, 2, 3],
        ),
      ];
    }

    try {
      final response =
          await _client.get(Uri.parse('$baseUrl/api/gastos/grupo/$grupoId'));

      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);
        return data.map((e) => Gasto.fromJson(e)).toList();
      }

      throw Exception('Error HTTP ${response.statusCode}: ${response.body}');
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<Gasto> createGasto({
    required String descripcion,
    required double monto,
    required int grupoId,
    required int pagadoPorId,
    required List<int> participantesIds,
    String? categoria,
    DateTime? fecha,
  }) async {
    if (useMockData) {
      return Gasto(
        id: DateTime.now().millisecondsSinceEpoch,
        descripcion: descripcion,
        monto: monto,
        grupoId: grupoId,
        pagadoPorId: pagadoPorId,
        pagadoPorNombre: 'Usuario $pagadoPorId',
        participantesIds: participantesIds,
        categoria: categoria,
        fecha: fecha ?? DateTime.now(),
      );
    }

    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/api/gastos'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'descripcion': descripcion,
          'monto': monto,
          'grupoId': grupoId,
          'pagadoPorId': pagadoPorId,
          'participantesIds': participantesIds,
          if (categoria != null) 'categoria': categoria,
          if (fecha != null) 'fecha': fecha.toIso8601String(),
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Gasto.fromJson(jsonDecode(response.body));
      }

      throw Exception('Error creando gasto');
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // BALANCES
  Future<List<Balance>> getBalancesGrupo(int grupoId) async {
    if (useMockData) {
      return [
        Balance(
          id: 1,
          deudor: 'Juan',
          acreedor: 'Dani',
          cantidad: 33.33,
          deudorId: 1,
          acreedorId: 2,
        ),
      ];
    }

    try {
      final response =
          await _client.get(Uri.parse('$baseUrl/api/balances/grupo/$grupoId'));

      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);
        return data.map((e) => Balance.fromJson(e)).toList();
      }

      throw Exception('Error cargando balances del grupo');
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // NOTIFICACIONES
  Future<List<Map<String, dynamic>>> getNotificaciones() async {
    try {
      final response = await _client.get(Uri.parse('$baseUrl/api/notificaciones'));
      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // TEST SEED
  Future<void> seedDatabase() async {
    try {
      final response = await _client.post(Uri.parse('$baseUrl/api/test/seed'));
      if (response.statusCode != 200) {
        throw Exception('Error al poblar la base de datos');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}
