import '../api/api_client.dart';
import '../models/grupo.dart';

class GrupoRepository {
  final ApiService apiService = ApiService();

  Future<List<Grupo>> getGrupos() async {
    return await apiService.getGrupos();
  }

  Future<Grupo> createGrupo(String nombre) async {
    return await apiService.createGrupo(nombre);
  }
}
