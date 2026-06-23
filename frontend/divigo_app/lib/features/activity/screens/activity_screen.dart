import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/network/api_client.dart';
import 'dart:convert';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  List<dynamic> _movimientos = [];
  bool _isLoading = true;
  double _ingresosTotales = 0.0;
  double _gastosTotales = 0.0;
  String _selectedDateFilter = 'Este Mes';
  String _selectedCategoryFilter = 'Todas';

  @override
  void initState() {
    super.initState();
    _loadActivity();
  }

  Future<void> _loadActivity() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.user?['id'];
    if (userId != null) {
      try {
        final response = await ApiClient.get('/usuarios/$userId/dashboard');
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final movs = data['ultimosMovimientos'] as List<dynamic>? ?? [];
          
          double ingresos = 0.0;
          double gastos = 0.0;
          
          for (var mov in movs) {
            final monto = (mov['monto'] ?? 0.0).toDouble();
            final pagadoPorMi = mov['pagadoPorMi'] == true;
            if (pagadoPorMi) {
              gastos += monto; // Si yo lo pagué, es un gasto mío
            } else {
              ingresos += monto; // Si otro lo pagó y estoy involucrado (simplificado)
            }
          }
          
          setState(() {
            _movimientos = movs;
            _ingresosTotales = ingresos;
            _gastosTotales = gastos;
            _isLoading = false;
          });
        }
      } catch (e) {
        if (mounted) setState(() => _isLoading = false);
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    String avatarUrl = 'https://ui-avatars.com/api/?name=${user?['nombre'] ?? 'User'}';
    if (user?['avatarUrl'] != null) {
      String cleanPath = user!['avatarUrl'].toString().replaceAll('/api/uploads/', '/uploads/');
      avatarUrl = '${ApiClient.serverUrl}$cleanPath';
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white.withOpacity(0.8),
        elevation: 0,
        scrolledUnderElevation: 4,
        toolbarHeight: 70,
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundImage: NetworkImage(avatarUrl),
            ),
            const SizedBox(width: 12),
            Text(
              'DiviGO',
              style: textTheme.titleLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, size: 28, color: AppColors.primary),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            // Period Balance Summary
            Center(
              child: Column(
                children: [
                  Text('Saldo Total del Periodo', style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Text('\$${(_ingresosTotales - _gastosTotales).abs().toStringAsFixed(2)}', style: textTheme.displayMedium?.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary)),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: _buildSummaryCard('Ingresos', '\$${_ingresosTotales.toStringAsFixed(2)}', Icons.arrow_downward, AppColors.accent)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildSummaryCard('Gastos', '\$${_gastosTotales.toStringAsFixed(2)}', Icons.arrow_upward, AppColors.secondary)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Date Filter Chips
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildFilterChip('Este Mes'),
                  _buildFilterChip('Últimos 3 meses'),
                  _buildFilterChip('2023'),
                  _buildFilterChip('Personalizado'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Category Filter Bento
            Row(
              children: [
                Expanded(child: _buildCategoryBento(icon: Icons.category_outlined, label: 'Todas', color: AppColors.primary)),
                const SizedBox(width: 12),
                Expanded(child: _buildCategoryBento(icon: Icons.shopping_bag_outlined, label: 'Compras', color: AppColors.secondary)),
                const SizedBox(width: 12),
                Expanded(child: _buildCategoryBento(icon: Icons.restaurant_outlined, label: 'Comida', color: AppColors.accent)),
                const SizedBox(width: 12),
                Expanded(child: _buildCategoryBento(icon: Icons.more_horiz, label: 'Otros', color: AppColors.textSecondary)),
              ],
            ),
            const SizedBox(height: 32),

            // Transactions List
            _buildDateGroup('Recientes'),
            const SizedBox(height: 12),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_movimientos.isEmpty)
              const Center(child: Text("No hay movimientos registrados"))
            else
              ..._movimientos.map((mov) {
                final pagadoPorMi = mov['pagadoPorMi'] == true;
                final monto = (mov['monto'] ?? 0.0).toDouble();
                final String cat = mov['categoria'] ?? '';
                
                IconData icon;
                Color iconBg;
                if (cat == 'Comida') {
                  icon = Icons.restaurant_outlined;
                  iconBg = const Color(0xFFFDE8E8);
                } else if (cat == 'Transporte') {
                  icon = Icons.directions_transit_outlined;
                  iconBg = const Color(0xFFE8F4FD);
                } else if (cat == 'Ocio') {
                  icon = Icons.local_activity_outlined;
                  iconBg = const Color(0xFFFEF6E1);
                } else if (cat == 'Compras') {
                  icon = Icons.shopping_bag_outlined;
                  iconBg = const Color(0xFFE2DFFF);
                } else {
                  icon = Icons.receipt_long_outlined;
                  iconBg = const Color(0xFFEAE6F4);
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: _buildTransactionItem(
                    icon: icon,
                    title: mov['descripcion'],
                    subtitle: cat,
                    amount: '${pagadoPorMi ? '+' : '-'}\$${monto.toStringAsFixed(2)}',
                    isNegative: !pagadoPorMi,
                    iconBg: iconBg,
                  ),
                );
              }),

            const SizedBox(height: 100), // Space for bottom nav
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem({required Color color, required String label}) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedDateFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedDateFilter = label;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: isSelected ? null : Border.all(color: Colors.transparent),
          boxShadow: isSelected ? [] : [
            BoxShadow(color: AppColors.primary.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryBento({required IconData icon, required String label, required Color color}) {
    final isSelected = _selectedCategoryFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategoryFilter = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isSelected ? Border.all(color: color, width: 2) : Border.all(color: Colors.transparent, width: 2),
          boxShadow: isSelected ? [] : [
            BoxShadow(color: AppColors.primary.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? color : AppColors.textSecondary, size: 24),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: isSelected ? color : AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildDateGroup(String date) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        date.toUpperCase(),
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildTransactionItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String amount,
    required bool isNegative,
    Color? iconBg,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBg ?? const Color(0xFFEAE6F4),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: isNegative ? AppColors.primary : AppColors.accent, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: isNegative ? AppColors.secondary : AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String amount, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(amount, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
