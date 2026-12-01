import 'package:flutter/material.dart';

import '../models/profile_avatars.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/avatar_service.dart';
import '../services/store_service.dart';
import '../widgets/avatar_picker.dart';
import '../widgets/card_collection.dart';
import '../widgets/ui_kit.dart';
import 'instructions_screen.dart';
import 'login_screen.dart';
import 'purchase_history_screen.dart';
import 'settings_screen.dart';

/// Pestaña Perfil: datos del jugador, estadísticas, historial de pagos,
/// ayuda, configuración y cierre de sesión.
class ProfileScreen extends StatefulWidget {
  final UserModel? user;

  const ProfileScreen({super.key, this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AvatarService _avatarService = AvatarService();
  final AuthService _auth = AuthService();
  final ApiService _api = ApiService();
  AvatarSelection _avatar = const AvatarSelection();
  Map<String, dynamic>? _stats;
  Set<String> _owned = {};
  bool _isAdmin = false;

  String get _username => widget.user?.username ?? 'Jugador';

  @override
  void initState() {
    super.initState();
    _loadAvatar();
    _loadStats();
    _loadOwned();
    _loadRole();
  }

  Future<void> _loadAvatar() async {
    final saved = await _avatarService.load();
    if (!mounted) return;
    setState(() => _avatar = saved);
  }

  Future<void> _loadStats() async {
    try {
      final resp = await _api.get('/api/usuarios/me/estadisticas', auth: true);
      if (!mounted) return;
      if (resp.ok && resp.data is Map) {
        setState(() => _stats = Map<String, dynamic>.from(resp.data as Map));
      }
    } catch (_) {
      // Sin conexión: simplemente no se muestran las estadísticas.
    }
  }

  Future<void> _loadOwned() async {
    try {
      final list = await StoreService().myPurchases();
      if (!mounted) return;
      setState(() => _owned = list.map((c) => c.clave).toSet());
    } catch (_) {
      // Sin conexión: no se muestran insignias.
    }
  }

  Future<void> _loadRole() async {
    final admin = await _auth.isAdmin();
    if (!mounted) return;
    setState(() => _isAdmin = admin);
  }

  Future<void> _changeAvatar() async {
    final selection = await showAvatarPicker(context, _avatar);
    if (selection == null) return;
    await _avatarService.save(selection);
    if (!mounted) return;
    setState(() => _avatar = selection);
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Cerrar sesión'),
        content: Text('¿Deseas salir de la cuenta $_username?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Salir',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await _auth.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Mi perfil',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppColors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    if (_stats != null) ...[
                      const SizedBox(height: 14),
                      _buildStats(),
                    ],
                    const SizedBox(height: 20),
                    const SectionTitle(
                      icon: Icons.person_rounded,
                      text: 'Mi cuenta',
                    ),
                    const SizedBox(height: 12),
                    AppCard(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        children: [
                          _tile(
                            Icons.receipt_long_rounded,
                            'Historial de pagos',
                            'Tus compras y recibos',
                            () => _open(const PurchaseHistoryScreen()),
                          ),
                          _tile(
                            Icons.help_outline_rounded,
                            'Cómo se juega',
                            'Reglas y puntaje',
                            () => _open(
                              InstructionsScreen(user: widget.user, fromProfile: true),
                            ),
                          ),
                          _tile(
                            Icons.settings_rounded,
                            'Configuración',
                            'Sonido, vibración, contraseña y más',
                            () => _open(const SettingsScreen()),
                          ),
                          _tile(
                            Icons.logout_rounded,
                            'Cerrar sesión',
                            null,
                            _logout,
                            color: AppColors.danger,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const CardCollection(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tile(
    IconData icon,
    String title,
    String? subtitle,
    VoidCallback onTap, {
    Color color = AppColors.blue,
  }) {
    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: color == AppColors.danger ? color : AppColors.ink,
          ),
        ),
        subtitle: subtitle == null
            ? null
            : Text(subtitle, style: const TextStyle(color: AppColors.muted)),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        onTap: onTap,
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.hero,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _changeAvatar,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.gold,
                  ),
                  child: ProfileAvatar(selection: _avatar, radius: 30),
                ),
                Positioned(
                  right: -3,
                  bottom: -3,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.edit, size: 13, color: AppColors.blue),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (_isAdmin)
                      _badge(Icons.admin_panel_settings_rounded, 'Administrador'),
                    if (_owned.contains('premium'))
                      _badge(Icons.workspace_premium_rounded, 'Premium'),
                    if (_owned.contains('insignia_catracho'))
                      _badge(Icons.flag_rounded, 'Catracho'),
                    if (_owned.contains('donacion'))
                      _badge(Icons.volunteer_activism_rounded, 'Colaborador'),
                    if (!_isAdmin && _owned.isEmpty)
                      _badge(Icons.sports_esports_rounded, 'Jugador'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.gold),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats() {
    final s = _stats ?? const <String, dynamic>{};
    final played = (s['intentos'] as num?)?.toInt() ?? 0;
    final won = (s['ganadas'] as num?)?.toInt() ?? 0;
    final pct = ((s['promedioVictorias'] as num?)?.toDouble() ?? 0).round();
    return Row(
      children: [
        Expanded(child: _statTile(Icons.sports_esports_rounded, '$played', 'Partidas')),
        const SizedBox(width: 10),
        Expanded(child: _statTile(Icons.emoji_events_rounded, '$won', 'Victorias')),
        const SizedBox(width: 10),
        Expanded(child: _statTile(Icons.percent_rounded, '$pct%', 'Efectividad')),
      ],
    );
  }

  Widget _statTile(IconData icon, String value, String label) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        children: [
          Icon(icon, color: AppColors.blueLight, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
        ],
      ),
    );
  }
}
