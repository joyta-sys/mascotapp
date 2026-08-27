import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mascotapp/services/auth_service.dart';
import 'package:mascotapp/theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  User? _currentUser;
  Map<String, dynamic>? _userProfile;
  bool _isLoading = true;
  String _errorMessage = '';

  int _selectedIndex = 0;

  final List<Map<String, dynamic>> _menuItems = [
    {'icon': Icons.dashboard, 'label': 'Dashboard'},
    {'icon': Icons.pets, 'label': 'Mascotas'},
    {'icon': Icons.favorite, 'label': 'Adopciones'},
    {'icon': Icons.warning_amber, 'label': 'Alertas'},
    {'icon': Icons.chat, 'label': 'Mensajes'},
    {'icon': Icons.people, 'label': 'Voluntarios'},
    {'icon': Icons.person, 'label': 'Mi Perfil'},
    {'icon': Icons.settings, 'label': 'Configuración'},
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      _currentUser = _authService.getCurrentUser();

      if (_currentUser == null) {
        setState(() {
          _errorMessage = 'No hay usuario autenticado';
          _isLoading = false;
        });
        return;
      }

      try {
        final response = await Supabase.instance.client
            .from('usuarios')
            .select('*')
            .eq('id', _currentUser!.id)
            .maybeSingle();

        if (response == null) {
          setState(() {
            _userProfile = {
              'nombre': _currentUser!.email?.split('@').first ?? 'Usuario',
              'rol': 'adoptante',
              'email': _currentUser!.email,
              'id': _currentUser!.id,
            };
            _isLoading = false;
          });
        } else {
          setState(() {
            _userProfile = response;
            _isLoading = false;
          });
        }
      } catch (e) {
        setState(() {
          _userProfile = {
            'nombre': _currentUser!.email?.split('@').first ?? 'Usuario',
            'rol': 'adoptante',
            'email': _currentUser!.email,
            'id': _currentUser!.id,
          };
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al cargar los datos: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorRed),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _authService.logout();
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  String _getRolLabel(String? rol) {
    switch (rol) {
      case 'adoptante':
        return 'Adoptante';
      case 'fundacion':
        return 'Fundación';
      case 'veterinaria':
        return 'Veterinaria';
      case 'donante':
        return 'Donante';
      case 'voluntario':
        return 'Voluntario';
      case 'administrador':
        return 'Administrador';
      case 'moderador':
        return 'Moderador';
      case 'hogar_paso':
        return 'Hogar de Paso';
      default:
        return 'Usuario';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width > 800;

    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.primaryGreen),
        ),
      );
    }

    if (!isDesktop) {
      return _buildMobileLayout();
    }

    return Scaffold(
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(
            child: Container(
              color: Colors.grey.shade50,
              child: _buildMainContent(),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================
  // 🖥️ SIDEBAR (Menú lateral de escritorio)
  // ============================================
  Widget _buildSidebar() {
    return Container(
      width: 250,
      color: Colors.white,
      child: Column(
        children: [
          // Logo
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.pets, size: 28, color: AppTheme.primaryGreen),
                const SizedBox(width: 8),
                Text(
                  'MascotApp',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Perfil
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppTheme.primaryGreen.withOpacity(0.1),
                  child: Text(
                    (_userProfile?['nombre'] ?? 'U')[0].toUpperCase(),
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _userProfile?['nombre'] ?? 'Usuario',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  _getRolLabel(_userProfile?['rol']),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Menú
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _menuItems.length,
              itemBuilder: (context, index) {
                final item = _menuItems[index];
                final bool isSelected = _selectedIndex == index;
                final String label = item['label'] as String;

                return ListTile(
                  leading: Icon(
                    item['icon'] as IconData,
                    color: isSelected
                        ? AppTheme.primaryGreen
                        : Colors.grey.shade600,
                  ),
                  title: Text(
                    label,
                    style: TextStyle(
                      color: isSelected
                          ? AppTheme.primaryGreen
                          : Colors.grey.shade700,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                  tileColor: isSelected
                      ? AppTheme.primaryGreen.withOpacity(0.08)
                      : Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  onTap: () {
                    // ✅ Si es "Mi Perfil", navegar a la pantalla de perfil
                    if (label == 'Mi Perfil') {
                      Navigator.pushNamed(context, '/profile');
                    } else if (label == 'Mensajes') {
                      Navigator.pushNamed(context, '/chats');
                    } else {
                      setState(() {
                        _selectedIndex = index;
                      });
                    }
                  },
                );
              },
            ),
          ),

          // Cerrar sesión
          const Divider(height: 1),
          ListTile(
            leading: Icon(Icons.logout, color: AppTheme.errorRed),
            title: Text(
              'Cerrar Sesión',
              style: TextStyle(color: AppTheme.errorRed),
            ),
            onTap: _logout,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ============================================
  // 📄 CONTENIDO PRINCIPAL
  // ============================================
  Widget _buildMainContent() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabecera
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _menuItems[_selectedIndex]['label'] as String,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Bienvenido de vuelta, ${_userProfile?['nombre'] ?? 'Usuario'}',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  DateTime.now().toString().split(' ')[0],
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Contenido según página seleccionada
          Expanded(child: _buildPageContent()),
        ],
      ),
    );
  }

  // ============================================
  // 📄 CONTENIDO DE CADA PÁGINA
  // ============================================
  Widget _buildPageContent() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardContent();
      case 1:
        return _buildPlaceholder('Mascotas');
      case 2:
        return _buildPlaceholder('Adopciones');
      case 3:
        return _buildPlaceholder('Alertas');
      case 4:
        return _buildPlaceholder('Mensajes');
      case 5:
        return _buildPlaceholder('Voluntarios');
      case 6:
        return _buildPlaceholder('Mi Perfil');
      case 7:
        return _buildPlaceholder('Configuración');
      default:
        return const SizedBox();
    }
  }

  // ============================================
  // 🏠 DASHBOARD
  // ============================================
  Widget _buildDashboardContent() {
    return GridView.count(
      crossAxisCount: 4,
      crossAxisSpacing: 20,
      mainAxisSpacing: 20,
      childAspectRatio: 1.5,
      children: [
        _buildDashboardCard(
          icon: Icons.pets,
          label: 'Mascotas',
          value: '12',
          color: AppTheme.primaryGreen,
        ),
        _buildDashboardCard(
          icon: Icons.favorite,
          label: 'Adopciones',
          value: '8',
          color: Colors.pink.shade400,
        ),
        _buildDashboardCard(
          icon: Icons.warning_amber,
          label: 'Alertas Activas',
          value: '3',
          color: AppTheme.accentOrange,
        ),
        _buildDashboardCard(
          icon: Icons.people,
          label: 'Voluntarios',
          value: '45',
          color: Colors.blue.shade600,
        ),
      ],
    );
  }

  Widget _buildDashboardCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 28, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    label,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // 📱 DISEÑO PARA MÓVIL
  // ============================================
  Widget _buildMobileLayout() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MascotApp'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Cerrar Sesión',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryGreen),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_errorMessage.isNotEmpty) _buildErrorBanner(),
                  _buildMobileUserHeader(),
                  const SizedBox(height: 20),
                  _buildMobileWelcomeCard(),
                  const SizedBox(height: 24),
                  const Text(
                    'Acciones Rápidas',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildMobileQuickActions(),
                  const SizedBox(height: 20),
                  const Center(
                    child: Text(
                      'MascotApp v1.0.0',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // ============================================
  // 📱 WIDGETS PARA MÓVIL
  // ============================================

  Widget _buildErrorBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.errorRed.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.errorRed.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.error, color: AppTheme.errorRed),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _errorMessage,
              style: TextStyle(color: AppTheme.errorRed),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileUserHeader() {
    return Row(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: AppTheme.primaryGreen,
          child: Text(
            (_userProfile?['nombre'] ?? 'U')[0].toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '¡Hola, ${_userProfile?['nombre'] ?? 'Usuario'}!',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _getRolLabel(_userProfile?['rol']),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileWelcomeCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.pets, size: 40, color: AppTheme.primaryGreen),
            const SizedBox(height: 8),
            const Text(
              'Bienvenido a MascotApp',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '${_userProfile?['nombre'] ?? 'Usuario'}, estamos felices de tenerte aquí. En MascotApp conectamos corazones con mascotas que necesitan un hogar.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileQuickActions() {
    final List<Map<String, dynamic>> actions = [
      {'icon': Icons.pets, 'label': 'Mascotas', 'color': AppTheme.primaryGreen},
      {
        'icon': Icons.favorite,
        'label': 'Adopciones',
        'color': Colors.pink.shade400,
      },
      {
        'icon': Icons.warning_amber,
        'label': 'Alertas',
        'color': AppTheme.accentOrange,
      },
      {
        'icon': Icons.chat,
        'label': 'Mensajes',
        'color': Colors.purple.shade400,
      },
      {
        'icon': Icons.person,
        'label': 'Mi Perfil',
        'color': Colors.blue.shade600,
      },
      {
        'icon': Icons.volunteer_activism,
        'label': 'Voluntariado',
        'color': Colors.deepOrange.shade400,
      },
    ];

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.2,
      children: actions.map((action) {
        return _buildMobileActionCard(
          icon: action['icon'],
          label: action['label'],
          color: action['color'],
        );
      }).toList(),
    );
  }

  Widget _buildMobileActionCard({
  required IconData icon,
  required String label,
  required Color color,
}) {
  return InkWell(
    onTap: () {
      if (label == 'Mi Perfil') {
        Navigator.pushNamed(context, '/profile');
      } else if (label == 'Mensajes') {
        Navigator.pushNamed(context, '/chats');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${label} - Próximamente'),
            backgroundColor: AppTheme.primaryGreen,
          ),
        );
      }
    },
    borderRadius: BorderRadius.circular(12),
    child: Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.15),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 32,
            color: color,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
  // ============================================
  // 🧩 PLACEHOLDER
  // ============================================
  Widget _buildPlaceholder(String title) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.construction, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'Página "$title" en construcción',
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w300,
            ),
          ),
        ],
      ),
    );
  }
}
