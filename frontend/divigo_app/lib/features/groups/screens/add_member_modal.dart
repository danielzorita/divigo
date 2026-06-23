import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/api/api_client.dart';

class AddMemberModal extends StatefulWidget {
  final int grupoId;

  const AddMemberModal({super.key, required this.grupoId});

  @override
  State<AddMemberModal> createState() => _AddMemberModalState();
}

class _AddMemberModalState extends State<AddMemberModal> {
  final ApiService apiService = ApiService();
  bool _isLoading = false;
  List<Map<String, dynamic>> _usuarios = [];
  bool _isFetching = true;

  @override
  void initState() {
    super.initState();
    _fetchUsuarios();
  }

  Future<void> _fetchUsuarios() async {
    try {
      final usuarios = await apiService.getUsuarios();
      if (mounted) {
        setState(() {
          _usuarios = usuarios;
          _isFetching = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isFetching = false);
    }
  }

  void _addUsuario(int usuarioId) async {
    setState(() => _isLoading = true);
    try {
      await apiService.addUsuarioAGrupo(widget.grupoId, usuarioId);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.black87),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                const SizedBox(height: 24),
                Text(
                  'Añadir Miembro',
                  style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w800, color: const Color(0xFF111827)),
                ),
                const SizedBox(height: 8),
                Text(
                  'Selecciona a quién quieres añadir a este grupo.',
                  style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF6B7280)),
                ),
                const SizedBox(height: 24),
                if (_isFetching)
                  const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator(color: Color(0xFF007AFF))))
                else if (_usuarios.isEmpty)
                  Center(child: Padding(padding: const EdgeInsets.all(32), child: Text('No hay usuarios disponibles', style: GoogleFonts.inter(color: Colors.grey))))
                else
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.4,
                    child: ListView.builder(
                      itemCount: _usuarios.length,
                      itemBuilder: (context, index) {
                        final u = _usuarios[index];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFFEBEBFF),
                            child: Text(
                              (u['nombre'] as String).substring(0, 1).toUpperCase(),
                              style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: const Color(0xFF007AFF)),
                            ),
                          ),
                          title: Text(u['nombre'], style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: const Color(0xFF111827))),
                          subtitle: Text(u['email'], style: GoogleFonts.inter(fontSize: 13, color: Colors.grey)),
                          trailing: _isLoading
                              ? const SizedBox.shrink()
                              : IconButton(
                                  icon: const Icon(Icons.person_add_rounded, color: Color(0xFF007AFF)),
                                  onPressed: () => _addUsuario(u['id'] as int),
                                ),
                          onTap: _isLoading ? null : () => _addUsuario(u['id'] as int),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
