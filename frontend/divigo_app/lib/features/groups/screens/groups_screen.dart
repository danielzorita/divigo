import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/models/grupo.dart';
import '../../../data/repositories/group_repository.dart';
import 'group_detail_screen.dart';
import 'create_group_screen.dart';
import '../../../core/services/auth_service.dart';
import '../../../data/api/api_client.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final GrupoRepository repository = GrupoRepository();
  final ApiService apiService = ApiService();
  String _userName = '';
  int _userId = 1;
  double _teDeben = 0.0;
  double _debes = 0.0;
  bool _isLoadingDashboard = true;

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final name = await AuthService().getNombre();
    final userId = await AuthService().getUserId();
    setState(() {
      _userName = name.isNotEmpty ? name : 'Usuario';
      _userId = userId ?? 1;
    });
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    try {
      final dashboard = await apiService.getDashboard(_userId);
      setState(() {
        _teDeben = dashboard['teDeben'] ?? 0.0;
        _debes = dashboard['debes'] ?? 0.0;
        _isLoadingDashboard = false;
      });
    } catch (e) {
      setState(() => _isLoadingDashboard = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7), // iOS Grouped Background
      appBar: AppBar(
        backgroundColor: const Color(0xFFF2F2F7),
        elevation: 0,
        toolbarHeight: 70,
        leadingWidth: 70,
        leading: Padding(
          padding: const EdgeInsets.only(left: 20.0, top: 10, bottom: 10),
          child: ClipOval(
            child: Image.asset(
              'assets/images/avatar.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: const Color(0xFF007AFF).withOpacity(0.2),
                child: const Icon(Icons.person, color: Color(0xFF007AFF)),
              ),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF007AFF)), // Apple Blue
            onPressed: () async {
              try {
                await apiService.seedDatabase();
                setState(() => _isLoadingDashboard = true);
                _loadDashboard();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Base de datos poblada con datos de prueba.')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
          )
        ],
      ),
      body: FutureBuilder<List<Grupo>>(
        future: repository.getGrupos(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.black),
            );
          }

          final grupos = snapshot.data ?? [];

          return RefreshIndicator(
            color: const Color(0xFF007AFF),
            onRefresh: () async {
              setState(() => _isLoadingDashboard = true);
              _loadDashboard();
              setState(() {});
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hola, ${_userName.split(" ").first}',
                    style: GoogleFonts.inter(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      letterSpacing: -1.2,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildBalanceCard(),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Tus Grupos',
                        style: GoogleFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'Ver todos',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF007AFF), // Apple Blue
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (grupos.isEmpty) 
                    _buildEmptyState(context)
                  else
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16), // iOS style radius
                      ),
                      child: Column(
                        children: [
                          for (int i = 0; i < grupos.length; i++) ...[
                            _buildGroupListTile(context, grupos[i]),
                            if (i < grupos.length - 1)
                              const Divider(height: 1, thickness: 0.5, color: Color(0xFFE5E5EA), indent: 76),
                          ]
                        ],
                      ),
                    ),
                  const SizedBox(height: 100), // Bottom padding for FAB
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateGroupScreen(),
            ),
          ).then((_) => setState(() {}));
        },
        backgroundColor: const Color(0xFF007AFF),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          'Nuevo Grupo',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 16),
        ),
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ]
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Te deben',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: const Color(0xFF8E8E93), // iOS Secondary Gray
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isLoadingDashboard ? '...' : '${_teDeben.toStringAsFixed(2)} €',
                  style: GoogleFonts.inter(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF34C759), // iOS Green
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 40,
            width: 1,
            color: const Color(0xFFE5E5EA), // iOS Divider
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Debes',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: const Color(0xFF8E8E93), // iOS Secondary Gray
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isLoadingDashboard ? '...' : '${_debes.toStringAsFixed(2)} €',
                  style: GoogleFonts.inter(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFFF3B30), // iOS Red
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupListTile(BuildContext context, Grupo grupo) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GroupDetailScreen(grupo: grupo),
            ),
          ).then((_) => setState(() {}));
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF007AFF).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.group_rounded,
                  color: Color(0xFF007AFF),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      grupo.nombre,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 17,
                        color: Colors.black,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${grupo.participantes?.length ?? 0} miembros',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: const Color(0xFF8E8E93),
                      ),
                    )
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFFC6C6C8),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 20),
      child: Column(
        children: [
          Image.asset('assets/images/empty_groups.png', height: 120),
          const SizedBox(height: 24),
          Text(
            'Aún no hay grupos',
            style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
          ),
          const SizedBox(height: 8),
          Text(
            'Crea un grupo para empezar a dividir gastos.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 15, color: const Color(0xFF8E8E93), height: 1.4),
          ),
        ],
      ),
    );
  }
}
