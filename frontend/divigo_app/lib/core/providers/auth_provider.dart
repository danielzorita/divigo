import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/api_client.dart';

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  Map<String, dynamic>? _user;
  bool _isLoading = false;

  bool get isAuthenticated => _isAuthenticated;
  Map<String, dynamic>? get user => _user;
  bool get isLoading => _isLoading;

  Future<void> checkAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');
    if (token != null) {
      _isAuthenticated = true;
      _user = {
        'id': prefs.getInt('user_id'),
        'nombre': prefs.getString('user_nombre'),
        'email': prefs.getString('user_email'),
        'avatarUrl': prefs.getString('user_avatar'),
      };
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      final response = await ApiClient.post('/auth/login', body: {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await _saveAuthData(data);
        return true;
      }
    } catch (e) {
      debugPrint('Login error: $e');
    } finally {
      _setLoading(false);
    }
    return false;
  }

  Future<bool> register(String nombre, String email, String password) async {
    _setLoading(true);
    try {
      final response = await ApiClient.post('/auth/register', body: {
        'nombre': nombre,
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Auto-login after registration
        return await login(email, password);
      }
    } catch (e) {
      debugPrint('Register error: $e');
    } finally {
      _setLoading(false);
    }
    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _isAuthenticated = false;
    _user = null;
    notifyListeners();
  }

  Future<void> updateProfile() async {
    if (_user == null || _user!['id'] == null) return;
    try {
      final response = await ApiClient.get('/usuarios/${_user!['id']}');
      if (response.statusCode == 200) {
        final userData = jsonDecode(response.body);
        final prefs = await SharedPreferences.getInstance();
        if (userData['avatarUrl'] != null) {
          await prefs.setString('user_avatar', userData['avatarUrl']);
          _user!['avatarUrl'] = userData['avatarUrl'];
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('Update profile error: $e');
    }
  }

  Future<void> uploadAvatar(String filePath) async {
    if (_user == null || _user!['id'] == null) return;
    try {
      final response = await ApiClient.uploadFile('/usuarios/${_user!['id']}/avatar', filePath);
      if (response.statusCode == 200) {
        await updateProfile();
      }
    } catch (e) {
      debugPrint('Upload avatar error: $e');
    }
  }

  Future<void> _saveAuthData(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', data['token']);
    await prefs.setInt('user_id', data['userId']);
    await prefs.setString('user_nombre', data['nombre']);
    await prefs.setString('user_email', data['email']);
    
    _isAuthenticated = true;
    _user = {
      'id': data['userId'],
      'nombre': data['nombre'],
      'email': data['email'],
    };
    notifyListeners();
    // Fetch profile to get avatar
    await updateProfile();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
