import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/network/api_client.dart';
import 'package:go_router/go_router.dart';
import 'dart:convert';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../activity/screens/create_transaction_screen.dart';

class GroupDetailScreen extends StatefulWidget {
  final String groupId;

  const GroupDetailScreen({super.key, required this.groupId});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  Map<String, dynamic>? _grupo;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGroupDetails();
  }

  Future<void> _loadGroupDetails() async {
    try {
      final response = await ApiClient.get('/grupos/${widget.groupId}/detalles');
      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            _grupo = jsonDecode(response.body);
            _isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_grupo == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
        body: const Center(child: Text("Error al cargar el grupo")),
      );
    }

    final textTheme = Theme.of(context).textTheme;
    final movimientos = _grupo!['movimientos'] as List<dynamic>? ?? [];
    final participantes = _grupo!['participantes'] as List<dynamic>? ?? [];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          _grupo!['nombre'] ?? 'Grupo',
          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Participantes', style: textTheme.titleLarge),
            const SizedBox(height: 16),
            SizedBox(
              height: 60,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: participantes.length,
                itemBuilder: (context, index) {
                  final p = participantes[index];
                  String avatarUrl = 'https://ui-avatars.com/api/?name=${p['nombre']}';
                  if (p['avatarUrl'] != null) {
                    String cleanPath = p['avatarUrl'].toString().replaceAll('/api/uploads/', '/uploads/');
                    avatarUrl = '${ApiClient.serverUrl}$cleanPath';
                  }
                  return Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: Column(
                      children: [
                        CircleAvatar(radius: 20, backgroundImage: NetworkImage(avatarUrl)),
                        const SizedBox(height: 4),
                        Text(p['nombre'], style: const TextStyle(fontSize: 10)),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            Text('Gastos del Grupo', style: textTheme.titleLarge),
            const SizedBox(height: 16),
            if (movimientos.isEmpty)
              const Center(child: Text("No hay gastos aún"))
            else
              ...movimientos.map((mov) {
                final pagadoPorMi = mov['pagadoPorMi'] == true;
                final monto = (mov['monto'] ?? 0.0).toDouble();
                final String cat = mov['categoria'] ?? 'Otros';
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

                return Container(
                  margin: const EdgeInsets.only(bottom: 12.0),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(color: AppColors.primary.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: iconBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, color: AppColors.primary),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(mov['descripcion'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 2),
                            Text(cat, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                      Text(
                        '${pagadoPorMi ? '+' : '-'}\$${monto.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: !pagadoPorMi ? AppColors.secondary : AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => const CreateTransactionScreen(),
          ));
        },
        backgroundColor: AppColors.primary,
        elevation: 4,
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }
}
