import '../api/api_client.dart';
import '../models/balance.dart';

class BalanceRepository {
  final ApiService apiService = ApiService();

  Future<List<Balance>> getBalancesGrupo(int grupoId) async {
    return await apiService.getBalancesGrupo(grupoId);
  }
}
