import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../activity/screens/activity_screen.dart';
import '../../activity/screens/create_transaction_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../statistics/screens/statistics_screen.dart';
import '../../payments/screens/pagos_screen.dart';
import 'dashboard_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // Placeholder screens for the other tabs
  final List<Widget> _screens = [
    const DashboardScreen(),
    const ActivityScreen(),
    const PagosScreen(),
    const StatisticsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      // Floating Action Button
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => const CreateTransactionScreen(),
          ));
        },
        child: const Icon(Icons.add, size: 32),
      ),
      // Bottom Navigation Bar with custom styling (rounded top)
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, -10),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8),
            child: BottomNavigationBar(
              elevation: 0,
              backgroundColor: Colors.transparent,
              type: BottomNavigationBarType.fixed,
              currentIndex: _selectedIndex,
              selectedItemColor: AppColors.primary,
              unselectedItemColor: AppColors.textSecondary,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
              onTap: (index) => setState(() => _selectedIndex = index),
              items: [
                _buildNavItem(Icons.home_rounded, 'Inicio', 0),
                _buildNavItem(Icons.history_toggle_off_rounded, 'Actividad', 1),
                _buildNavItem(Icons.payments_rounded, 'Pagos', 2),
                _buildNavItem(Icons.leaderboard_rounded, 'Estadísticas', 3),
                _buildNavItem(Icons.person_outline_rounded, 'Perfil', 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _selectedIndex == index;
    return BottomNavigationBarItem(
      icon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(icon, color: isSelected ? Colors.white : AppColors.textSecondary, size: 24),
      ),
      label: label,
    );
  }
}
