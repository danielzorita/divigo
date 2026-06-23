import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/foundation.dart';

class AuthService {
  static String get baseUrl => kIsWeb ? 'http://localhost:8080/api' : 'http://10.0.2.2:8080/api';
  static const String tokenKey = 'jwt_token';

  static const String nameKey = 'user_name';
  static const String emailKey = 'user_email';

  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data.containsKey('token')) {
          final token = data['token'];
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(tokenKey, token);
          if (data.containsKey('nombre')) {
            await prefs.setString(nameKey, data['nombre']);
          }
          if (data.containsKey('email')) {
            await prefs.setString(emailKey, data['email']);
          }
          if (data.containsKey('userId')) {
            await prefs.setInt('user_id', data['userId']);
          }
          return true;
        }
      }
      return false;
    } catch (e) {
      throw Exception('Error logging in: $e');
    }
  }

  Future<bool> register(String email, String password, String nombre) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password, 'nombre': nombre}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data.containsKey('token')) {
          final token = data['token'];
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(tokenKey, token);
          if (data.containsKey('nombre')) {
            await prefs.setString(nameKey, data['nombre']);
          }
          if (data.containsKey('email')) {
            await prefs.setString(emailKey, data['email']);
          }
          if (data.containsKey('userId')) {
            await prefs.setInt('user_id', data['userId']);
          }
          return true;
        }
      }
      return false;
    } catch (e) {
      throw Exception('Error registering: $e');
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
    await prefs.remove(nameKey);
    await prefs.remove(emailKey);
    await prefs.remove('user_id');
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  Future<String> getNombre() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(nameKey) ?? '';
  }

  Future<String> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(emailKey) ?? '';
  }

  Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  Future<bool> updateProfile(String nombre, String email) async {
    try {
      final userId = await getUserId();
      if (userId == null) return false;

      final token = await getToken();
      final response = await http.put(
        Uri.parse('$baseUrl/usuarios/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'nombre': nombre, 'email': email}),
      );

      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(nameKey, nombre);
        await prefs.setString(emailKey, email);
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
