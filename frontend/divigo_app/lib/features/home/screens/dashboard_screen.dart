import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'package:go_router/go_router.dart';
import '../../../core/components/fintech_card.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/network/api_client.dart';
import 'dart:convert';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  double _teDeben = 0.0;
  double _debes = 0.0;
  List<dynamic> _grupos = [];
  List<dynamic> _movimientos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.user?['id'];
    if (userId != null) {
      try {
        final response = await ApiClient.get('/usuarios/$userId/dashboard');
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          setState(() {
            _teDeben = (data['teDeben'] ?? 0.0).toDouble();
            _debes = (data['debes'] ?? 0.0).toDouble();
            _grupos = data['grupos'] ?? [];
            _movimientos = data['ultimosMovimientos'] ?? [];
            _isLoading = false;
          });
        }
      } catch (e) {
        setState(() => _isLoading = false);
      }
    } else {
      setState(() => _isLoading = false);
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
            // 1. Hero Balance Card
            FintechCard(
              padding: const EdgeInsets.all(32),
              child: Stack(
                children: [
                  // Glow Effect (Simulation)
                  Positioned(
                    top: -40,
                    right: -40,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withOpacity(0.05),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Balance Total', style: textTheme.labelMedium),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text('\$', style: textTheme.headlineSmall?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 4),
                          Text(
                            _isLoading ? '...' : (_teDeben - _debes).toStringAsFixed(2),
                            style: textTheme.displaySmall?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          const Icon(Icons.trending_up, color: AppColors.accent, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            '+2.5% este mes',
                            style: textTheme.labelMedium?.copyWith(color: AppColors.accent, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // 2. Quick Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionItem(
                  icon: Icons.add_circle_outline_rounded,
                  label: 'Añadir Gasto',
                  isPrimary: true,
                  onTap: () {
                    context.push('/group/1'); // Ideally we'd open a general create transaction, but let's just do an alert or push
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Usa el botón inferior (+) para crear gastos')));
                  },
                ),
                _buildActionItem(
                  icon: Icons.account_balance_wallet_rounded,
                  label: 'Mis Deudas',
                  onTap: () {
                    // This should switch tabs to index 2 (Pagos), but GoRouter can't easily switch IndexedStack without state.
                    // We can just show a SnackBar or navigate
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ve a la pestaña Pagos para ver tus deudas')));
                  },
                ),
                _buildActionItem(
                  icon: Icons.credit_card_rounded,
                  label: 'Tarjetas',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tarjetas: Próximamente')));
                  },
                ),
              ],
            ),
            const SizedBox(height: 32),

            // 3. Mis Grupos
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Mis Grupos', style: textTheme.titleLarge),
                TextButton(
                  onPressed: () {},
                  child: Text('Ver todos', style: textTheme.labelMedium?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: _isLoading 
                ? const Center(child: CircularProgressIndicator())
                : _grupos.isEmpty 
                  ? const Center(child: Text("Aún no tienes grupos"))
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      itemCount: _grupos.length,
                      itemBuilder: (context, index) {
                        final grupo = _grupos[index];
                        final saldo = (grupo['saldoUsuario'] ?? 0.0).toDouble();
                        String amountText;
                        Color amountColor;
                        if (saldo > 0) {
                          amountText = 'Te deben \$${saldo.toStringAsFixed(2)}';
                          amountColor = AppColors.accent;
                        } else if (saldo < 0) {
                          amountText = 'Debes \$${(-saldo).toStringAsFixed(2)}';
                          amountColor = AppColors.textSecondary;
                        } else {
                          amountText = 'Estás al día';
                          amountColor = AppColors.textPrimary;
                        }

                        // Colors based on index to look dynamic
                        final isEven = index % 2 == 0;
                        final iconBg = isEven ? const Color(0xFFCFE5FF) : const Color(0xFFA5F863);
                        final iconColor = isEven ? AppColors.secondary : const Color(0xFF214600);
                        final icon = isEven ? Icons.group_work : Icons.people_alt;

                        return Padding(
                          padding: const EdgeInsets.only(right: 16.0),
                          child: _buildGroupCard(
                            context,
                            id: grupo['id'].toString(),
                            title: grupo['nombre'],
                            amountText: amountText,
                            amountColor: amountColor,
                            icon: icon,
                            iconBg: iconBg,
                            iconColor: iconColor,
                            participantes: grupo['totalParticipantes'] ?? 1,
                            avatares: grupo['avataresParticipantes'] ?? [],
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 32),

            // 4. Últimos Movimientos
            Text('Últimos movimientos', style: textTheme.titleLarge),
            const SizedBox(height: 16),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_movimientos.isEmpty)
              const Center(child: Text("No hay movimientos recientes"))
            else
              ..._movimientos.map((mov) {
                final pagadoPorMi = mov['pagadoPorMi'] == true;
                final monto = (mov['monto'] ?? 0.0).toDouble();
                final String cat = mov['categoria'] ?? '';
                
                IconData icon;
                Color iconBg;
                if (cat == 'Comida') {
                  icon = Icons.restaurant;
                  iconBg = const Color(0xFFFDE8E8);
                } else if (cat == 'Transporte') {
                  icon = Icons.directions_transit;
                  iconBg = const Color(0xFFE8F4FD);
                } else if (cat == 'Ocio') {
                  icon = Icons.local_activity;
                  iconBg = const Color(0xFFFEF6E1);
                } else {
                  icon = Icons.receipt_long;
                  iconBg = const Color(0xFFEAE6F4);
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: _buildTransactionItem(
                    context,
                    icon: icon,
                    title: mov['descripcion'],
                    subtitle: pagadoPorMi ? 'Pagado por ti' : 'Pagado por otro',
                    amount: '${pagadoPorMi ? '+' : '-'}\$${monto.toStringAsFixed(2)}',
                    isNegative: !pagadoPorMi,
                    iconBg: iconBg,
                  ),
                );
              }),
            
            const SizedBox(height: 100), // Space for bottom nav and FAB
          ],
        ),
      ),
    );
  }

  Widget _buildActionItem({required IconData icon, required String label, bool isPrimary = false, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: isPrimary ? const LinearGradient(colors: [AppColors.primary, AppColors.secondary]) : null,
            color: isPrimary ? null : const Color(0xFFEAE6F4),
            boxShadow: isPrimary
                ? [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))]
                : null,
          ),
          child: Icon(icon, color: isPrimary ? Colors.white : AppColors.primary, size: 24),
        ),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildGroupCard(
    BuildContext context, {
    required String id,
    required String title,
    required String amountText,
    required Color amountColor,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    int participantes = 1,
    List<dynamic> avatares = const [],
  }) {
    return GestureDetector(
      onTap: () {
        context.push('/group/$id');
      },
      child: Container(
      width: 180,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text(amountText, style: TextStyle(color: amountColor, fontSize: 12, fontWeight: FontWeight.w600)),
          const Spacer(),
          // Stacked avatars placeholder
          Row(
            children: [
              if (avatares.isNotEmpty)
                _buildAvatar(avatares[0] != null ? '${ApiClient.serverUrl}${avatares[0].toString().replaceAll('/api/uploads/', '/uploads/')}' : 'https://ui-avatars.com/api/?name=U1'),
              if (avatares.length > 1)
                Transform.translate(offset: const Offset(-8, 0), child: _buildAvatar(avatares[1] != null ? '${ApiClient.serverUrl}${avatares[1].toString().replaceAll('/api/uploads/', '/uploads/')}' : 'https://ui-avatars.com/api/?name=U2')),
              if (participantes > 2)
                Transform.translate(
                  offset: const Offset(-16, 0),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2DFFF),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Center(child: Text('+${participantes - 2}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary))),
                  ),
                ),
            ],
          ),
        ],
      ),
    ));
  }

  Widget _buildAvatar(String url) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        image: DecorationImage(image: NetworkImage(url), fit: BoxFit.cover),
      ),
    );
  }

  Widget _buildTransactionItem(BuildContext context, {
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
        color: Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg ?? const Color(0xFFEAE6F4),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: isNegative ? AppColors.textPrimary : AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }
}
