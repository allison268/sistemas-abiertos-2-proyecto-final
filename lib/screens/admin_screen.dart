import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/ui_kit.dart';
import 'admin_payments_tab.dart';
import 'levels_screen.dart';
import 'login_screen.dart';
import 'server_stats_screen.dart';

/// Panel del administrador dentro de la app: métricas del servidor y lista de
/// jugadores. Solo se llega aquí con una cuenta de administrador.
class AdminScreen extends StatelessWidget {
  /// Si viene dentro de la barra de abajo, esto cambia a la pestaña Jugar.
  final VoidCallback? onPlay;

  const AdminScreen({super.key, this.onPlay});

  Future<void> _play(BuildContext context) async {
    if (onPlay != null) {
      onPlay!();
      return;
    }
    final user = await AuthService().getCurrentUser();
    if (!context.mounted) return;
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => LevelsScreen(user: user)));
  }

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Cerrar sesión'),
        content: const Text('¿Deseas salir del panel del administrador?'),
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
    await AuthService().logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text(
            'Panel del administrador',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          backgroundColor: AppColors.blue,
          foregroundColor: Colors.white,
          elevation: 0,
          actions: [
            if (onPlay == null)
              IconButton(
                tooltip: 'Entrar al juego',
                onPressed: () => _play(context),
                icon: const Icon(Icons.sports_esports_rounded),
              ),
            IconButton(
              tooltip: 'Cerrar sesión',
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: AppColors.gold,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Color(0xFFB9CCF5),
            labelStyle: TextStyle(fontWeight: FontWeight.w800),
            tabs: [
              Tab(icon: Icon(Icons.insights_rounded), text: 'Métricas'),
              Tab(icon: Icon(Icons.groups_rounded), text: 'Jugadores'),
              Tab(icon: Icon(Icons.payments_rounded), text: 'Pagos'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            ServerStatsScreen(embedded: true),
            _PlayersTab(),
            AdminPaymentsTab(),
          ],
        ),
      ),
    );
  }
}

/// Lista de jugadores registrados, con sus partidas y mejor puntaje.
class _PlayersTab extends StatefulWidget {
  const _PlayersTab();

  @override
  State<_PlayersTab> createState() => _PlayersTabState();
}

class _PlayersTabState extends State<_PlayersTab> {
  final ApiService _api = ApiService();
  List<Map<String, dynamic>>? _players;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final resp = await _api.get('/api/admin/usuarios', auth: true);
      if (!mounted) return;
      if (resp.ok && resp.data is List) {
        setState(() {
          _players = (resp.data as List)
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
          _error = null;
        });
      } else {
        setState(() => _error = resp.message);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  Future<bool?> _confirm(String title, String text, String action, {bool danger = false}) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title),
        content: Text(text, style: const TextStyle(height: 1.4)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              action,
              style: TextStyle(color: danger ? AppColors.danger : AppColors.blue),
            ),
          ),
        ],
      ),
    );
  }

  void _toast(String text, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: error ? AppColors.danger : AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Genera una contraseña temporal y la muestra una sola vez.
  Future<void> _tempPassword(Map<String, dynamic> p) async {
    final ok = await _confirm(
      'Contraseña temporal',
      'Se creará una contraseña nueva para ${p['usuario']}. La anterior dejará de funcionar.',
      'Generar',
    );
    if (ok != true) return;
    try {
      final resp = await _api.post(
        '/api/admin/usuarios/${p['id']}/contrasena-temporal',
        {},
        auth: true,
      );
      if (!mounted) return;
      if (!resp.ok || resp.data is! Map) {
        _toast(resp.message, error: true);
        return;
      }
      final temp = '${(resp.data as Map)['contrasena']}';
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Contraseña temporal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Entrégasela a ${p['usuario']}. Solo se muestra esta vez.'),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.sky,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SelectableText(
                  temp,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    color: AppColors.blue,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: temp));
                if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              },
              child: const Text('Copiar y cerrar'),
            ),
          ],
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      _toast(e.message, error: true);
    }
  }

  Future<void> _deleteUser(Map<String, dynamic> p) async {
    final ok = await _confirm(
      'Eliminar usuario',
      'Se eliminará a ${p['usuario']} y todas sus partidas. Esta acción no se puede deshacer.',
      'Eliminar',
      danger: true,
    );
    if (ok != true) return;
    try {
      final resp = await _api.delete('/api/admin/usuarios/${p['id']}', auth: true);
      if (!mounted) return;
      if (resp.ok) {
        _toast('Usuario eliminado');
        _load();
      } else {
        _toast(resp.message, error: true);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      _toast(e.message, error: true);
    }
  }

  String _date(dynamic raw) {
    final d = DateTime.tryParse('$raw')?.toLocal();
    if (d == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: SafeArea(
        child: _players == null ? _waiting() : _list(_players!),
      ),
    );
  }

  Widget _waiting() {
    if (_error == null) return const Center(child: CircularProgressIndicator());
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 54, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, fontSize: 15),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 200,
              child: GradientButton(
                label: 'Reintentar',
                icon: Icons.refresh_rounded,
                onPressed: _load,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(List<Map<String, dynamic>> players) {
    final admins = players.where((p) => p['rol'] == 'admin').length;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionTitle(
                    icon: Icons.groups_rounded,
                    text:
                        '${players.length} usuarios registrados · $admins administrador${admins == 1 ? '' : 'es'}',
                  ),
                  const SizedBox(height: 14),
                  for (final p in players) _playerCard(p),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _playerCard(Map<String, dynamic> p) {
    final isAdmin = p['rol'] == 'admin';
    final games = (p['partidas'] as num?)?.toInt() ?? 0;
    final won = (p['ganadas'] as num?)?.toInt() ?? 0;
    final best = (p['mejor'] as num?)?.toInt() ?? 0;
    final since = _date(p['registro']);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: isAdmin ? AppColors.goldSoft : AppColors.sky,
              child: Icon(
                isAdmin
                    ? Icons.admin_panel_settings_rounded
                    : Icons.person_rounded,
                color: isAdmin ? const Color(0xFFB8860B) : AppColors.blue,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '${p['usuario']}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InfoPill(
                        text: isAdmin ? 'Admin' : 'Jugador',
                        color: isAdmin
                            ? const Color(0xFFB8860B)
                            : AppColors.blueLight,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$games partidas · $won ganadas',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12.8,
                    ),
                  ),
                  if (since.isNotEmpty)
                    Text(
                      'Registro: $since',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            if (!isAdmin)
              PopupMenuButton<String>(
                tooltip: 'Acciones',
                icon: const Icon(Icons.more_vert_rounded, color: AppColors.muted),
                onSelected: (value) {
                  if (value == 'temp') _tempPassword(p);
                  if (value == 'delete') _deleteUser(p);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'temp',
                    child: Text('Contraseña temporal'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Eliminar usuario',
                      style: TextStyle(color: AppColors.danger),
                    ),
                  ),
                ],
              ),
            if (best > 0)
              Column(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: AppColors.gold,
                    size: 22,
                  ),
                  Text(
                    '$best',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFB8860B),
                    ),
                  ),
                  const Text(
                    'mejor',
                    style: TextStyle(fontSize: 10.5, color: AppColors.muted),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
