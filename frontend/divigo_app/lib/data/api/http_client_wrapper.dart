
import 'package:http/http.dart' as http;
import '../../core/services/auth_service.dart';

class AuthHttpClient extends http.BaseClient {
  final http.Client _inner = http.Client();
  final AuthService _authService = AuthService();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final token = await _authService.getToken();
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    final response = await _inner.send(request);
    if (response.statusCode == 401) {
      await _authService.logout();
      // En una app real de Flutter aquí usaríamos un EventBus o un GlobalKey<NavigatorState> para redirigir al login
      // de forma automática, pero por ahora solo borramos el token para que en el próximo recargo pida login.
    }
    return response;
  }
}
