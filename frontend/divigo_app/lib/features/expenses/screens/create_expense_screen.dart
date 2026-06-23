import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/api/api_client.dart';
import '../../../core/services/auth_service.dart';

import '../../../data/models/grupo.dart';

class CreateExpenseScreen extends StatefulWidget {
  final Grupo grupo;

  const CreateExpenseScreen({super.key, required this.grupo});

  @override
  State<CreateExpenseScreen> createState() => _CreateExpenseScreenState();
}

class _CreateExpenseScreenState extends State<CreateExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descripcionController = TextEditingController();
  final _montoController = TextEditingController();
  final ApiService apiService = ApiService();
  bool _isLoading = false;
  int _currentUserId = 1;
  String _currentUserName = 'U';
  DateTime _selectedDate = DateTime.now();
  String _selectedCategoria = 'Comida';
  int _splitMethod = 0; // 0=Igual, 1=Exacto, 2=Porcentaje
  int _pagadorId = 1;
  String _pagadorNombre = 'Tú';
  Set<int> _selectedParticipantes = {};

  @override
  void initState() {
    super.initState();
    _selectedParticipantes = widget.grupo.participantes?.map((p) => p.id).toSet() ?? {};
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    final authService = AuthService();
    final userId = await authService.getUserId();
    final userName = await authService.getNombre();
    if (userId != null) {
      setState(() {
        _currentUserId = userId;
        _pagadorId = userId;
        if (userName.isNotEmpty) {
           _currentUserName = userName;
        }
      });
    }
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        await apiService.createGasto(
          descripcion: _descripcionController.text,
          monto: double.parse(_montoController.text.replaceAll(',', '.')),
          grupoId: widget.grupo.id,
          pagadoPorId: _pagadorId,
          participantesIds: _selectedParticipantes.toList(),
          categoria: _selectedCategoria,
          fecha: _selectedDate,
        );
        if (mounted) Navigator.pop(context);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: Colors.black87,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            // Drag Handle
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Color(0xFF007AFF), size: 28),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Añadir Gasto',
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF111827),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48), // Balance for center alignment
                ],
              ),
            ),
            const Divider(color: Color(0xFFF3F4F6), thickness: 1, height: 32),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Amount Section
                      Text(
                        'Cantidad',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF4B5563),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            '€',
                            style: GoogleFonts.inter(
                              fontSize: 48,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF4B5563),
                            ),
                          ),
                          const SizedBox(width: 12),
                          IntrinsicWidth(
                            child: TextFormField(
                              controller: _montoController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              style: GoogleFonts.inter(
                                fontSize: 64,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFF111827),
                                letterSpacing: -2,
                              ),
                              decoration: InputDecoration(
                                hintText: '0.00',
                                hintStyle: GoogleFonts.inter(
                                  fontSize: 64,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.grey.shade300,
                                ),
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                errorBorder: InputBorder.none,
                                disabledBorder: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                isDense: true,
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) return 'Requerido';
                                if (double.tryParse(value.replaceAll(',', '.')) == null) return 'Inválido';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            children: [
                              Icon(Icons.keyboard_arrow_up_rounded, color: Colors.grey.shade400, size: 28),
                              Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey.shade400, size: 28),
                            ],
                          )
                        ],
                      ),
                      const SizedBox(height: 32),
                      
                      // Description Input
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.edit_note_rounded, color: Color(0xFF4B5563), size: 24),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _descripcionController,
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF111827),
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Cena en Dorsia',
                                  hintStyle: GoogleFonts.inter(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey.shade400,
                                  ),
                                  border: InputBorder.none,
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) return 'Requerido';
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Categories Row
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: _showCategoryPicker,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F4F9),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                      CircleAvatar(
                                        radius: 14,
                                        backgroundColor: const Color(0xFF007AFF).withOpacity(0.1),
                                        child: Icon(
                                          _getCategoryIcon(_selectedCategoria), 
                                          size: 16, 
                                          color: const Color(0xFF007AFF)
                                        ),
                                      ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _selectedCategoria,
                                      style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: const Color(0xFF111827)),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400, size: 20),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: InkWell(
                              onTap: _selectDate,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F4F9),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.calendar_today_rounded, size: 20, color: Color(0xFF6B7280)),
                                    const SizedBox(width: 8),
                                    Text(
                                      _formatDate(_selectedDate),
                                      style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: const Color(0xFF111827)),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400, size: 20),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 32),
                      const Divider(color: Color(0xFFF3F4F6), thickness: 1),
                      const SizedBox(height: 24),
                      
                      // Split details
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Detalles de división',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF111827),
                            ),
                          ),
                          Text(
                            'Avanzado',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF007AFF),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Paid by
                      InkWell(
                        onTap: _showPayerPicker,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Pagado por',
                                style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF4B5563), fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(width: 16),
                              _buildPayerAvatar(),
                              const Spacer(),
                              Text(
                                _pagadorNombre,
                                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF111827)),
                              ),
                              const SizedBox(width: 8),
                              Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey.shade400),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // For whom (Participants)
                      InkWell(
                        onTap: _showParticipantsPicker,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Para quién',
                                style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF4B5563), fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(width: 16),
                              const Spacer(),
                              Text(
                                _selectedParticipantes.length == (widget.grupo.participantes?.length ?? 1)
                                    ? 'Todos'
                                    : '${_selectedParticipantes.length} personas',
                                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF111827)),
                              ),
                              const SizedBox(width: 8),
                              Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey.shade400),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Segmented Control
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E7EB), // A bit darker gray
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            _buildSplitOption(0, 'Igual'),
                            _buildSplitOption(1, 'Exacto'),
                            _buildSplitOption(2, 'Porcentaje'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Bottom Button
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007AFF), // Apple Blue
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 3,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.check_circle_outline_rounded, size: 24),
                            const SizedBox(width: 8),
                            Text(
                              'Guardar Gasto',
                              style: GoogleFonts.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPayerAvatar() {
    return const SizedBox(
      height: 32,
      width: 32,
      child: CircleAvatar(
        radius: 16,
        backgroundImage: AssetImage('assets/images/avatar.png'),
        backgroundColor: Colors.transparent,
      ),
    );
  }

  Widget _buildSplitOption(int index, String title) {
    bool isSelected = _splitMethod == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          if (index != 0) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('$title estará disponible pronto.')),
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: isSelected 
            ? BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ]
              )
            : null,
          child: Center(
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500, 
                fontSize: 14, 
                color: isSelected ? const Color(0xFF111827) : const Color(0xFF4B5563)
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String cat) {
    switch(cat) {
      case 'Transporte': return Icons.directions_car;
      case 'Alojamiento': return Icons.hotel;
      case 'Ocio': return Icons.movie;
      case 'Supermercado': return Icons.shopping_cart;
      case 'Comida':
      default: return Icons.restaurant;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return 'Hoy';
    }
    return '${date.day}/${date.month}';
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF111827),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _showCategoryPicker() {
    final categories = ['Comida', 'Transporte', 'Alojamiento', 'Supermercado', 'Ocio'];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Text('Seleccionar Categoría', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ...categories.map((c) => ListTile(
                leading: Icon(_getCategoryIcon(c), color: const Color(0xFF007AFF)),
                title: Text(c, style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
                onTap: () {
                  setState(() => _selectedCategoria = c);
                  Navigator.pop(context);
                },
              )),
              const SizedBox(height: 16),
            ],
          ),
        );
      }
    );
  }

  void _showPayerPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Text('¿Quién pagó?', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ...({ for (var p in widget.grupo.participantes ?? []) p.id : p }.values).map((p) => ListTile(
                leading: const CircleAvatar(
                  radius: 16,
                  backgroundImage: AssetImage('assets/images/avatar.png'),
                  backgroundColor: Colors.transparent,
                ),
                title: Text(p.id == _currentUserId ? 'Tú' : p.nombre, style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
                trailing: _pagadorId == p.id ? const Icon(Icons.check_circle, color: Color(0xFF007AFF)) : null,
                onTap: () {
                  setState(() {
                    _pagadorId = p.id;
                    _pagadorNombre = p.id == _currentUserId ? 'Tú' : p.nombre;
                  });
                  Navigator.pop(context);
                },
              )),
              const SizedBox(height: 16),
            ],
          ),
        );
      }
    );
  }

  void _showParticipantsPicker() {
    final uniqueParticipantes = { for (var p in widget.grupo.participantes ?? []) p.id : p }.values.toList();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 16),
                    Text('¿Para quién es el gasto?', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    ...uniqueParticipantes.map((p) => CheckboxListTile(
                      secondary: const CircleAvatar(
                        radius: 16,
                        backgroundImage: AssetImage('assets/images/avatar.png'),
                        backgroundColor: Colors.transparent,
                      ),
                      title: Text(p.id == _currentUserId ? 'Tú' : p.nombre, style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
                      value: _selectedParticipantes.contains(p.id),
                      activeColor: const Color(0xFF007AFF),
                      onChanged: (bool? checked) {
                        setModalState(() {
                          if (checked == true) {
                            _selectedParticipantes.add(p.id);
                          } else {
                            if (_selectedParticipantes.length > 1) {
                              _selectedParticipantes.remove(p.id);
                            }
                          }
                        });
                        setState(() {}); // Update the background screen too
                      },
                    )),
                  ],
                ),
              ),
            );
          }
        );
      }
    );
  }
}
