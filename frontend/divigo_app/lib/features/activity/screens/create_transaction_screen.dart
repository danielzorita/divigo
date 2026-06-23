import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/components/gradient_button.dart';

class CreateTransactionScreen extends StatefulWidget {
  const CreateTransactionScreen({super.key});

  @override
  State<CreateTransactionScreen> createState() => _CreateTransactionScreenState();
}

class _CreateTransactionScreenState extends State<CreateTransactionScreen> {
  bool _isExpense = true;
  int _selectedCategoryIndex = -1;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final List<Map<String, dynamic>> _categories = [
    {'icon': Icons.restaurant, 'label': 'Comida', 'color': AppColors.accent, 'bg': const Color(0xFFEAE6F4)},
    {'icon': Icons.directions_car, 'label': 'Transporte', 'color': const Color(0xFF275000), 'bg': const Color(0xFFA5F863)},
    {'icon': Icons.celebration, 'label': 'Ocio', 'color': const Color(0xFF0C006A), 'bg': const Color(0xFFE2DFFF)},
    {'icon': Icons.shopping_bag, 'label': 'Compras', 'color': const Color(0xFF001D34), 'bg': const Color(0xFF99CBFF)},
    {'icon': Icons.medical_services, 'label': 'Salud', 'color': const Color(0xFF93000A), 'bg': const Color(0xFFFFDAD6)},
    {'icon': Icons.more_horiz, 'label': 'Otros', 'color': AppColors.textSecondary, 'bg': const Color(0xFFE4E1EE)},
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Nuevo registro', style: textTheme.titleLarge?.copyWith(color: AppColors.primary)),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Type Selector (Tabs)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFECFA), // surface-container
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: _buildTabButton('Gasto', true)),
                      Expanded(child: _buildTabButton('Ingreso', false)),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Amount Input
                Text('MONTO DEL MOVIMIENTO', style: textTheme.labelMedium?.copyWith(color: AppColors.textSecondary, letterSpacing: 1.2)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text('\$', style: textTheme.displayMedium?.copyWith(color: AppColors.primary)),
                    const SizedBox(width: 8),
                    IntrinsicWidth(
                      child: TextField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: textTheme.displayMedium?.copyWith(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: '0.00',
                          hintStyle: textTheme.displayMedium?.copyWith(color: AppColors.textSecondary.withOpacity(0.5)),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Category Grid
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Categoría', style: textTheme.titleLarge),
                ),
                const SizedBox(height: 16),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final isSelected = _selectedCategoryIndex == index;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategoryIndex = index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: isSelected ? AppColors.primary : Colors.transparent, width: 2),
                          boxShadow: [
                            BoxShadow(color: AppColors.primary.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primary : cat['bg'],
                                shape: BoxShape.circle,
                              ),
                              child: Icon(cat['icon'], color: isSelected ? Colors.white : cat['color']),
                            ),
                            const SizedBox(height: 8),
                            Text(cat['label'], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 32),

                // Description
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Descripción (Opcional)', style: textTheme.labelMedium?.copyWith(color: AppColors.textSecondary)),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    hintText: '¿En qué gastaste?',
                    filled: true,
                    fillColor: const Color(0xFFF5F2FF), // surface-container-low
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  ),
                ),
                const SizedBox(height: 16),

                // Extra Details
                Row(
                  children: [
                    Expanded(
                      child: _buildDetailDropdown(icon: Icons.calendar_today, label: 'Hoy'),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildDetailDropdown(icon: Icons.groups_outlined, label: 'Personal'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Bottom Action Area
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppColors.background,
                    AppColors.background.withOpacity(0.8),
                    AppColors.background.withOpacity(0.0),
                  ],
                ),
              ),
              child: GradientButton(
                text: 'Confirmar registro',
                icon: Icons.check_circle,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Movimiento registrado')));
                  Navigator.of(context).pop();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String text, bool isExpenseTab) {
    final isSelected = _isExpense == isExpenseTab;
    return GestureDetector(
      onTap: () => setState(() => _isExpense = isExpenseTab),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)] : [],
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildDetailDropdown({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F2FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500))),
          const Icon(Icons.expand_more, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}
