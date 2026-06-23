import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/network/api_client.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE2DFFF), width: 2),
              ),
              child: CircleAvatar(
                radius: 18,
                backgroundImage: NetworkImage(avatarUrl),
              ),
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
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          children: [
            // Profile Header Section
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 128,
                        height: 128,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.bottomLeft,
                            end: Alignment.topRight,
                            colors: [AppColors.primary, AppColors.secondary],
                          ),
                          boxShadow: [
                            BoxShadow(color: AppColors.primary.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10)),
                          ],
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 4),
                          ),
                          child: CircleAvatar(
                            backgroundImage: NetworkImage(avatarUrl),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () async {
                            final picker = ImagePicker();
                            final image = await picker.pickImage(source: ImageSource.gallery);
                            if (image != null) {
                              await authProvider.uploadAvatar(image.path);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)],
                            ),
                            child: const Icon(Icons.edit, color: Colors.white, size: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(user?['nombre'] ?? 'Cargando...', style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const SizedBox(height: 4),
                  Text(user?['email'] ?? '', style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Menu Options
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: AppColors.primary.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10)),
                ],
              ),
              child: Column(
                children: [
                  _buildMenuItem(
                    icon: Icons.shield_outlined,
                    iconBg: const Color(0xFFE2DFFF),
                    iconColor: AppColors.primary,
                    title: 'Seguridad',
                    subtitle: 'Contraseña y Biometría',
                  ),
                  const Divider(height: 1, color: Color(0xFFE4E1EE)),
                  _buildMenuItem(
                    icon: Icons.payments_outlined,
                    iconBg: const Color(0xFFCFE5FF),
                    iconColor: AppColors.secondary,
                    title: 'Métodos de Pago',
                    subtitle: 'Tarjetas y Cuentas',
                  ),
                  const Divider(height: 1, color: Color(0xFFE4E1EE)),
                  _buildMenuItem(
                    icon: Icons.notifications_active_outlined,
                    iconBg: const Color(0xFFEAE6F4),
                    iconColor: AppColors.textSecondary,
                    title: 'Notificaciones',
                    subtitle: 'Alertas y Avisos',
                  ),
                  const Divider(height: 1, color: Color(0xFFE4E1EE)),
                  _buildMenuItem(
                    icon: Icons.help_center_outlined,
                    iconBg: const Color(0xFFEFECFA),
                    iconColor: AppColors.textSecondary,
                    title: 'Ayuda',
                    subtitle: 'Centro de Soporte',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Logout Button
            TextButton(
              onPressed: () {
                authProvider.logout();
              },
              style: TextButton.styleFrom(
                backgroundColor: AppColors.error.withOpacity(0.1),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.logout, color: AppColors.error),
                  const SizedBox(width: 8),
                  Text('Cerrar Sesión', style: textTheme.bodyLarge?.copyWith(color: AppColors.error, fontWeight: FontWeight.bold)),
                ],
              ),
            ),

            const SizedBox(height: 100), // Space for bottom nav
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard({
    required String title,
    required String amount,
    required Color amountColor,
    String? subtitle,
    IconData? icon,
    bool avatars = false,
    Color bgColor = Colors.white,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        border: bgColor != Colors.white ? Border.all(color: Colors.white, width: 2) : null,
        boxShadow: bgColor == Colors.white ? [
          BoxShadow(color: AppColors.primary.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10)),
        ] : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(), style: const TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
          const SizedBox(height: 8),
          Text(amount, style: TextStyle(color: amountColor, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          if (subtitle != null && icon != null)
            Row(
              children: [
                Icon(icon, color: AppColors.accent, size: 14),
                const SizedBox(width: 4),
                Text(subtitle, style: const TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          if (avatars)
            Row(
              children: [
                _buildSmallAvatar('https://lh3.googleusercontent.com/aida-public/AB6AXuAHCadQbj6aQLoaUR_qZmOKyzo1ZIoYqr2ZIJGPcu36YQbWspGfWK6hRVDHIWT73fcRNNSXVySLpm8TNa8JlZxcY-9JlEX2_i1dyXjwaFV6-2z2AHeHaeVvf0EtvIOuMLjRpb7Gw3b5o4RV6v738eXD_BdosJg0-OVjAyJ3ChqWn0V-sL2848PH6cKXCa2B6n0fXHJ_8CqfsRaDo9xpiT7DFRADvhZvODqwR5A1zTEJCjEw1D0qgUWbMZsBlb_svzdT1vgn1n9GzIg'),
                Transform.translate(offset: const Offset(-8, 0), child: _buildSmallAvatar('https://lh3.googleusercontent.com/aida-public/AB6AXuC4UcjRWpsDI7EV1dij0s8aazI1_uQF4kN82PxD6fJqbjlcMt-WYqSDDy9Yr-FAW1muiMreGiTM9yGUEZzX5BhGMqQATCdhUkf7AQEwx2hn8jQNYNEpFHAlMR5gO3eXFJq5c1bl1NYZ6mbm-9rtEaYPhK3-nO0ooAeysLVyG9loHtakZ5EJQCJkJ8-RXYmFbwbrUkAxkAaEGwXpqqvEBnn8kK9G9yJfknpvdUNTlOgRA4vOjf3xq8PtyrlseE43rI_BKazHEyejg6I')),
                Transform.translate(
                  offset: const Offset(-16, 0),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Center(child: Text('+3', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white))),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildSmallAvatar(String url) {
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

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: () {},
    );
  }
}
