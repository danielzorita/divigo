import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/models/grupo.dart';
import '../../../data/repositories/expense_repository.dart';

class CreateExpenseScreen extends StatefulWidget {
  final Grupo grupo;

  const CreateExpenseScreen({
    super.key,
    required this.grupo,
  });

  @override
  State<CreateExpenseScreen> createState() => _CreateExpenseScreenState();
}

class _CreateExpenseScreenState extends State<CreateExpenseScreen> {
  final ExpenseRepository expenseRepository = ExpenseRepository();
  final _formKey = GlobalKey<FormState>();

  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();

  int selectedPaidById = 1;
  List<int> selectedParticipantsIds = [1];
  bool isLoading = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _createExpense() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await expenseRepository.createGasto(
        descripcion: _descriptionController.text,
        monto: double.parse(_amountController.text),
        grupoId: widget.grupo.id,
        pagadoPorId: selectedPaidById,
        participantesIds: selectedParticipantsIds,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('¡Gasto creado exitosamente!', style: GoogleFonts.inter()),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e', style: GoogleFonts.inter()),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 24),
      child: Text(
        title,
        style: GoogleFonts.outfit(
          fontWeight: FontWeight.bold,
          fontSize: 18,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildInputCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.deepPurple.shade900,
        foregroundColor: Colors.white,
        title: Text(
          'Nuevo Gasto',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Descripción del Gasto'),
              _buildInputCard(
                child: TextFormField(
                  controller: _descriptionController,
                  style: GoogleFonts.inter(fontSize: 16),
                  decoration: InputDecoration(
                    hintText: 'Ej: Cena, Taxi, Hotel',
                    hintStyle: GoogleFonts.inter(color: Colors.black38),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.transparent,
                    prefixIcon: Icon(Icons.receipt_long_rounded, color: Colors.indigo.shade400),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Ingresa una descripción';
                    return null;
                  },
                ),
              ),

              _buildSectionTitle('Monto Total'),
              _buildInputCard(
                child: TextFormField(
                  controller: _amountController,
                  style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.indigo.shade700),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    hintText: '0.00',
                    hintStyle: GoogleFonts.outfit(color: Colors.black38),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.transparent,
                    prefixIcon: Icon(Icons.attach_money_rounded, color: Colors.indigo.shade400, size: 28),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Ingresa un monto';
                    if (double.tryParse(value) == null) return 'Monto inválido';
                    if (double.parse(value) <= 0) return 'Mayor a 0';
                    return null;
                  },
                ),
              ),

              _buildSectionTitle('Pagado por'),
              _buildInputCard(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    value: selectedPaidById,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    icon: Icon(Icons.keyboard_arrow_down_rounded, color: Colors.indigo.shade400),
                    style: GoogleFonts.inter(fontSize: 16, color: Colors.black87),
                    items: [
                      const DropdownMenuItem(value: 1, child: Text('Usuario 1 (Yo)')),
                      const DropdownMenuItem(value: 2, child: Text('Usuario 2')),
                      const DropdownMenuItem(value: 3, child: Text('Usuario 3')),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => selectedPaidById = value);
                    },
                  ),
                ),
              ),

              _buildSectionTitle('Participantes'),
              _buildInputCard(
                child: Column(
                  children: [1, 2, 3].map((id) {
                    return CheckboxListTile(
                      title: Text(id == 1 ? 'Usuario 1 (Yo)' : 'Usuario $id', style: GoogleFonts.inter()),
                      activeColor: Colors.indigo,
                      checkColor: Colors.white,
                      value: selectedParticipantsIds.contains(id),
                      onChanged: (value) {
                        setState(() {
                          if (value == true) {
                            selectedParticipantsIds.add(id);
                          } else {
                            selectedParticipantsIds.remove(id);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _createExpense,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                        )
                      : Text(
                          'AÑADIR GASTO',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
