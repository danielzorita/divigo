import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../data/models/grupo.dart';
import '../../../data/models/gasto.dart';
import '../../../data/models/balance.dart';
import '../../../data/api/api_client.dart';
import '../../../core/services/auth_service.dart';
import '../../expenses/screens/create_expense_screen.dart';
import 'add_member_modal.dart';

class GroupDetailScreen extends StatefulWidget {
  final Grupo grupo;

  const GroupDetailScreen({super.key, required this.grupo});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> with SingleTickerProviderStateMixin {
  final ApiService apiService = ApiService();
  late TabController _tabController;
  int _currentUserId = 1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this); // 3 tabs now
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    final userId = await AuthService().getUserId();
    if (userId != null && mounted) {
      setState(() {
        _currentUserId = userId;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7), // iOS Grouped Background
      appBar: AppBar(
        backgroundColor: const Color(0xFFF2F2F7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF007AFF), size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF007AFF), size: 24),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => AddMemberModal(grupoId: widget.grupo.id),
              ).then((_) => setState(() {}));
            },
          )
        ],
      ),
      body: FutureBuilder<List<Gasto>>(
        future: apiService.getGastosGrupo(widget.grupo.id),
        builder: (context, snapshot) {
          final gastos = snapshot.data ?? [];
          double totalExpenses = gastos
              .where((g) => g.descripcion.toLowerCase() != 'liquidación')
              .fold(0, (sum, item) => sum + item.monto);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.grupo.nombre,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        fontSize: 34,
                        letterSpacing: -1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${widget.grupo.participantes?.length ?? 1} miembros • Gastos totales',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        color: const Color(0xFF8E8E93), // iOS Secondary
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          totalExpenses.toStringAsFixed(2),
                          style: GoogleFonts.inter(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                            letterSpacing: -1,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '€',
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF8E8E93),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildSegmentedControl(),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildGastosTab(gastos, snapshot.connectionState == ConnectionState.waiting),
                    _buildBalancesTab(),
                    _buildEstadisticasTab(gastos),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CreateExpenseScreen(grupo: widget.grupo),
            ),
          ).then((_) => setState(() {}));
        },
        backgroundColor: const Color(0xFF007AFF), // Apple Blue
        elevation: 2,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, size: 28, color: Colors.white),
      ),
    );
  }

  Widget _buildSegmentedControl() {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: const Color(0xFFE5E5EA), // iOS Segmented Control Background
        borderRadius: BorderRadius.circular(8),
      ),
      child: TabBar(
        controller: _tabController,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 1,
              offset: const Offset(0, 3),
            )
          ]
        ),
        labelColor: Colors.black,
        unselectedLabelColor: Colors.black,
        labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13, letterSpacing: -0.1),
        unselectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 13, letterSpacing: -0.1),
        tabs: const [
          Tab(text: "Gastos", height: 28),
          Tab(text: "Saldos", height: 28),
          Tab(text: "Gráficos", height: 28),
        ],
      ),
    );
  }

  Widget _buildGastosTab(List<Gasto> gastos, bool isWaiting) {
    if (isWaiting) {
      return const Center(child: CircularProgressIndicator(color: Colors.black));
    }

    if (gastos.isEmpty) {
      return Center(
        child: Text(
          'No hay gastos',
          style: GoogleFonts.inter(
            fontSize: 16,
            color: Colors.grey.shade500,
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF007AFF),
      onRefresh: () async {
        setState(() {});
      },
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 16, bottom: 100, left: 24, right: 24),
        itemCount: gastos.length + 1, // +1 for "Today" section header
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Text(
                'Hoy',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF6B7280),
                ),
              ),
            );
          }
          final gasto = gastos[index - 1];
          return _buildGastoItem(gasto);
        },
      ),
    );
  }

  Widget _buildGastoItem(Gasto gasto) {
    bool isLiquidacion = gasto.descripcion.toLowerCase() == 'liquidación';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isLiquidacion ? const Color(0xFF34C759).withOpacity(0.1) : const Color(0xFF007AFF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isLiquidacion ? Icons.currency_exchange_rounded : Icons.receipt_long_rounded,
              color: isLiquidacion ? const Color(0xFF34C759) : const Color(0xFF007AFF),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  gasto.descripcion,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 17,
                    color: Colors.black,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pagado por ${gasto.pagadoPorNombre}',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: const Color(0xFF8E8E93),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${gasto.monto.toStringAsFixed(2)} €',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.bold,
              fontSize: 17,
              color: Colors.black,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalancesTab() {
    return FutureBuilder<List<Balance>>(
      future: apiService.getBalancesGrupo(widget.grupo.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.black));
        }

        final balances = snapshot.data ?? [];

        if (balances.isEmpty) {
          return Center(
            child: Text(
              'Todo saldado',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.grey.shade500,
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(24),
          itemCount: balances.length,
          itemBuilder: (context, index) {
            final balance = balances[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Column(
                    children: [
                      const CircleAvatar(
                        radius: 20,
                        backgroundImage: AssetImage('assets/images/avatar.png'),
                        backgroundColor: Colors.transparent,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        balance.deudor,
                        style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, color: const Color(0xFF8E8E93)),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Icon(Icons.arrow_forward_rounded, color: Color(0xFFC6C6C8), size: 20),
                  ),
                  Column(
                    children: [
                      const CircleAvatar(
                        radius: 20,
                        backgroundImage: AssetImage('assets/images/avatar.png'),
                        backgroundColor: Colors.transparent,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        balance.acreedor,
                        style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, color: const Color(0xFF8E8E93)),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${balance.cantidad.toStringAsFixed(2)} €',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                          color: Colors.black,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (balance.deudorId == _currentUserId || balance.acreedorId == _currentUserId)
                        SizedBox(
                          height: 28,
                          child: ElevatedButton(
                            onPressed: () async {
                              try {
                                await apiService.createGasto(
                                  descripcion: 'Liquidación',
                                  monto: balance.cantidad,
                                  grupoId: widget.grupo.id,
                                  pagadoPorId: balance.deudorId,
                                  participantesIds: [balance.acreedorId],
                                );
                                if (!context.mounted) return;
                                setState(() {});
                              } catch (e) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Error al liquidar: $e')),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: balance.acreedorId == _currentUserId ? const Color(0xFF34C759) : const Color(0xFF007AFF),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              balance.acreedorId == _currentUserId ? 'Recibir' : 'Pagar',
                              style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
  Widget _buildEstadisticasTab(List<Gasto> gastos) {
    if (gastos.isEmpty) {
      return Center(
        child: Text(
          'No hay gastos para graficar',
          style: GoogleFonts.inter(fontSize: 16, color: Colors.grey.shade500),
        ),
      );
    }

    final Map<String, double> totalesPorCategoria = {};
    for (var gasto in gastos) {
      if (gasto.descripcion.toLowerCase() == 'liquidación') continue;
      final cat = gasto.categoria ?? 'Otros';
      totalesPorCategoria[cat] = (totalesPorCategoria[cat] ?? 0) + gasto.monto;
    }

    final colores = {
      'Comida': const Color(0xFFFF9500), // Apple Orange
      'Transporte': const Color(0xFF007AFF), // Apple Blue
      'Alojamiento': const Color(0xFF5856D6), // Apple Purple
      'Supermercado': const Color(0xFF34C759), // Apple Green
      'Ocio': const Color(0xFFFF2D55), // Apple Pink
      'Otros': const Color(0xFF8E8E93), // Apple Gray
    };

    double total = totalesPorCategoria.values.fold(0, (a, b) => a + b);

    List<PieChartSectionData> sections = [];
    totalesPorCategoria.forEach((categoria, cantidad) {
      final porcentaje = (cantidad / total) * 100;
      sections.add(
        PieChartSectionData(
          color: colores[categoria] ?? colores['Otros']!,
          value: cantidad,
          title: '${porcentaje.toStringAsFixed(1)}%',
          radius: 60,
          titleStyle: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
    });

    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 16, bottom: 100, left: 24, right: 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ]
        ),
        child: Column(
          children: [
            Text(
              'Gastos por Categoría',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: sections,
                  centerSpaceRadius: 40,
                  sectionsSpace: 2,
                ),
              ),
            ),
            const SizedBox(height: 32),
            ...totalesPorCategoria.entries.map((e) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: colores[e.key] ?? colores['Otros'],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      e.key,
                      style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.black),
                    ),
                    const Spacer(),
                    Text(
                      '${e.value.toStringAsFixed(2)} €',
                      style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
