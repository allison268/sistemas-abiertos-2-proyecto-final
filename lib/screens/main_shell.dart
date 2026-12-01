import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../widgets/ui_kit.dart';
import 'admin_screen.dart';
import 'levels_screen.dart';
import 'profile_screen.dart';
import 'ranking_screen.dart';
import 'store_screen.dart';

/// Estructura principal de la app: barra de abajo con Jugar, Ranking, Tienda y
/// Perfil. Si la cuenta es de administrador, aparece también Administración.
class MainShell extends StatefulWidget {
  final UserModel? user;

  /// Abre directo la pestaña de Administración (cuando entra el administrador).
  final bool startOnAdmin;

  const MainShell({super.key, this.user, this.startOnAdmin = false});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const int _adminIndex = 4;

  int _index = 0;
  bool _isAdmin = false;
  int _profileVisit = 0;
  final Set<int> _visited = {0};

  @override
  void initState() {
    super.initState();
    if (widget.startOnAdmin) {
      _isAdmin = true;
      _index = _adminIndex;
      _visited.add(_adminIndex);
    }
    _loadRole();
  }

  /// El servidor decide si la cuenta es de administrador.
  Future<void> _loadRole() async {
    final auth = AuthService();
    await auth.getCurrentUser();
    final admin = await auth.isAdmin();
    if (!mounted) return;
    setState(() => _isAdmin = admin || widget.startOnAdmin);
  }

  void _select(int i) {
    setState(() {
      _index = i;
      _visited.add(i);
      if (i == 3) _profileVisit++;
    });
  }

  Widget _page(int i) {
    if (!_visited.contains(i)) return const SizedBox.shrink();
    switch (i) {
      case 0:
        return LevelsScreen(user: widget.user);
      case 1:
        return const RankingScreen();
      case 2:
        return const StoreScreen();
      case 3:
        return ProfileScreen(key: ValueKey(_profileVisit), user: widget.user);
      default:
        return AdminScreen(onPlay: () => _select(0));
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = _isAdmin ? 5 : 4;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: List.generate(count, _page),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.sky,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.sports_esports_outlined),
            selectedIcon: Icon(Icons.sports_esports_rounded, color: AppColors.blue),
            label: 'Jugar',
          ),
          const NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events_rounded, color: AppColors.blue),
            label: 'Ranking',
          ),
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded, color: AppColors.blue),
            label: 'Tienda',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: AppColors.blue),
            label: 'Perfil',
          ),
          if (_isAdmin)
            const NavigationDestination(
              icon: Icon(Icons.admin_panel_settings_outlined),
              selectedIcon: Icon(
                Icons.admin_panel_settings_rounded,
                color: AppColors.blue,
              ),
              label: 'Admin',
            ),
        ],
      ),
    );
  }
}
