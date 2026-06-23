import '../api/api_client.dart';
import '../models/gasto.dart';

class ExpenseRepository {
  final ApiService apiService = ApiService();

  Future<List<Gasto>> getGastosGrupo(int grupoId) async {
    return await apiService.getGastosGrupo(grupoId);
  }

  Future<Gasto> createGasto({
    required String descripcion,
    required double monto,
    required int grupoId,
    required int pagadoPorId,
    required List<int> participantesIds,
  }) async {
    return await apiService.createGasto(
      descripcion: descripcion,
      monto: monto,
      grupoId: grupoId,
      pagadoPorId: pagadoPorId,
      participantesIds: participantesIds,
    );
  }
}
