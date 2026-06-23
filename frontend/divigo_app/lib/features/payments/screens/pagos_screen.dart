import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/network/api_client.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import 'dart:convert';

class PagosScreen extends StatefulWidget {
  const PagosScreen({super.key});

  @override
  State<PagosScreen> createState() => _PagosScreenState();
}

class _PagosScreenState extends State<PagosScreen> {
  bool _isLoading = true;
  List<dynamic> _misDeudas = [];
  List<dynamic> _meDeben = [];

  @override
  void initState() {
    super.initState();
    _loadDeudas();
  }

  Future<void> _loadDeudas() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.user?['id'];
    
    if (userId != null) {
      try {
        final response = await ApiClient.get('/usuarios/$userId/deudas');
        if (response.statusCode == 200) {
          if (mounted) {
            final data = jsonDecode(response.body) as Map<String, dynamic>;
            setState(() {
              _misDeudas = data['misDeudas'] ?? [];
              _meDeben = data['meDeben'] ?? [];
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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white.withOpacity(0.8),
        elevation: 0,
        scrolledUnderElevation: 4,
        toolbarHeight: 70,
        title: Text(
          'Pagos y Deudas',
          style: textTheme.titleLarge?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mis Deudas (Lo que debo)', style: textTheme.titleMedium?.copyWith(color: AppColors.secondary, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  if (_misDeudas.isEmpty)
                    const Padding(padding: EdgeInsets.only(bottom: 24), child: Text("No debes dinero a nadie. ¡Genial!"))
                  else
                    ..._misDeudas.map((deuda) => _buildDeudaCard(deuda, isMeDeben: false)),
                    
                  const SizedBox(height: 24),
                  
                  Text('Me Deben (Lo que me deben)', style: textTheme.titleMedium?.copyWith(color: AppColors.accent, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  if (_meDeben.isEmpty)
                    const Padding(padding: EdgeInsets.only(bottom: 24), child: Text("Nadie te debe dinero por ahora."))
                  else
                    ..._meDeben.map((deuda) => _buildDeudaCard(deuda, isMeDeben: true)),
                ],
              ),
            ),
    );
  }

  Widget _buildDeudaCard(dynamic deuda, {required bool isMeDeben}) {
    final textTheme = Theme.of(context).textTheme;
    final nombre = deuda['nombreOtroUsuario'] ?? 'Usuario';
    final monto = (deuda['monto'] ?? 0.0).toDouble();
    
    String avatarUrl = 'https://ui-avatars.com/api/?name=$nombre';
    if (deuda['avatarUrl'] != null) {
      String cleanPath = deuda['avatarUrl'].toString().replaceAll('/api/uploads/', '/uploads/');
      avatarUrl = '${ApiClient.serverUrl}$cleanPath';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage: NetworkImage(avatarUrl),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nombre, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                Text(
                  isMeDeben ? 'Te debe \$${monto.toStringAsFixed(2)}' : 'Le debes \$${monto.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: isMeDeben ? AppColors.accent : AppColors.secondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Simulación de liquidación de deuda completada.')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Liquidar'),
          ),
        ],
      ),
    );
  }
}
