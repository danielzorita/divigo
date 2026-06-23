import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/network/api_client.dart';

import 'dart:convert';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  bool _isLoading = true;
  double _totalGastado = 0.0;
  Map<String, double> _gastosPorCategoria = {};

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.user?['id'];
    
    if (userId != null) {
      try {
        final response = await ApiClient.get('/usuarios/$userId/dashboard');
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final movs = data['ultimosMovimientos'] as List<dynamic>? ?? [];
          
          double total = 0.0;
          Map<String, double> categorias = {};
          
          for (var mov in movs) {
            final monto = (mov['monto'] ?? 0.0).toDouble();
            final pagadoPorMi = mov['pagadoPorMi'] == true;
            if (pagadoPorMi) {
              total += monto;
              final cat = mov['categoria'] ?? 'Otros';
              categorias[cat] = (categorias[cat] ?? 0) + monto;
            }
          }
          
          if (mounted) {
            setState(() {
              _totalGastado = total;
              _gastosPorCategoria = categorias;
              _isLoading = false;
            });
          }
        } else {
          if (mounted) setState(() => _isLoading = false);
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header
            Text('Mis Estadísticas', style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 4),
            Text('Análisis de tus movimientos de este mes', style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 24),

            // Main Donut Chart Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: AppColors.primary.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10)),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Gastos por Categoría', style: textTheme.titleMedium?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFCFE5FF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('Este Mes', style: TextStyle(color: Color(0xFF001D34), fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  
                  if (_isLoading)
                    const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()))
                  else if (_totalGastado == 0)
                    const SizedBox(height: 200, child: Center(child: Text("No hay gastos registrados este mes.")))
                  else
                    // Donut Chart Simulation (Using CircularProgressIndicator or custom widget)
                  SizedBox(
                    height: 200,
                    width: 200,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        _buildDonutSegment(color: const Color(0xFFE4E1EE), value: 1.0, width: 16), // Background track
                        _buildDonutSegment(color: AppColors.accent, value: 0.85, width: 20),      // Green + Blue + Purple
                        _buildDonutSegment(color: AppColors.secondary, value: 0.65, width: 20),   // Blue + Purple
                        _buildDonutSegment(color: AppColors.primary, value: 0.40, width: 20),     // Purple
                        
                        // Center Text
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Total Gastado', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            Text('\$${_totalGastado.toStringAsFixed(2)}', style: textTheme.headlineMedium?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Legend
                  if (!_isLoading && _gastosPorCategoria.isNotEmpty)
                    Column(
                      children: _gastosPorCategoria.entries.map((e) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: _buildLegendItem(
                            e.key, 
                            '\$${e.value.toStringAsFixed(2)}', 
                            _getColorForCategory(e.key)
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 100), // Space for bottom nav
          ],
        ),
      ),
    );
  }

  Widget _buildDonutSegment({required Color color, required double value, required double width}) {
    return SizedBox(
      width: 200,
      height: 200,
      child: CircularProgressIndicator(
        value: value,
        strokeWidth: width,
        color: color,
        backgroundColor: Colors.transparent,
      ),
    );
  }

  Widget _buildLegendItem(String label, String amount, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w500)),
              Text(amount, style: TextStyle(color: color != const Color(0xFFE4E1EE) ? color : AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBarColumn(String month, double incomeFactor, double expenseFactor, bool isActive) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FractionallySizedBox(
                  widthFactor: 0.8,
                  child: Container(
                    height: 60 * incomeFactor,
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.primary : AppColors.primary.withOpacity(0.2),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                FractionallySizedBox(
                  widthFactor: 0.8,
                  child: Container(
                    height: 60 * expenseFactor,
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.accent : const Color(0xFF4FAFFF),
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(4)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            month,
            style: TextStyle(
              color: isActive ? AppColors.primary : AppColors.textSecondary,
              fontSize: 12,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Color _getColorForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'comida': return AppColors.primary;
      case 'transporte': return AppColors.secondary;
      case 'ocio': return AppColors.accent;
      default: return const Color(0xFFE4E1EE);
    }
  }

  Widget _buildChartLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
