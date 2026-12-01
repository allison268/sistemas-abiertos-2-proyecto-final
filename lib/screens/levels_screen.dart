import 'package:flutter/material.dart';

import '../models/card_symbol.dart';
import '../models/profile_avatars.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/avatar_service.dart';
import '../widgets/avatar_picker.dart';
import '../widgets/ui_kit.dart';
import 'game_screen.dart';

class _LevelStyle {
  final Color accent;
  const _LevelStyle(this.accent);
}

_LevelStyle _styleFor(int level) {
  switch (level) {
    case 1:
      return const _LevelStyle(Color(0xFF2E7D32));
    case 2:
      return const _LevelStyle(Color(0xFFEF6C00));
    case 3:
      return const _LevelStyle(Color(0xFFC62828));
    default:
      return const _LevelStyle(Color(0xFF607D8B));
  }
}

/// Pestaña Jugar: saludo corto, modo de juego y niveles. Lo demás (ranking,
/// tienda, perfil y administración) vive en la barra de abajo.
class LevelsScreen extends StatefulWidget {
  /// Usuario que inició sesión. De él se obtiene el progreso guardado.
  final UserModel? user;

  const LevelsScreen({super.key, this.user});

  @override
  State<LevelsScreen> createState() => _LevelsScreenState();
}

class _LevelsScreenState extends State<LevelsScreen> {
  late int _unlockedLevel;
  late Map<int, int> _bestScores;

  final AvatarService _avatarService = AvatarService();
  final AuthService _authService = AuthService();
  AvatarSelection _avatar = const AvatarSelection();
  GameMode _mode = GameMode.simbolos;

  String get _username => widget.user?.username ?? 'Jugador';

  @override
  void initState() {
    super.initState();
    _unlockedLevel = widget.user?.unlockedLevel ?? 1;
    _bestScores = Map<int, int>.from(widget.user?.bestScores ?? {});
    _loadAvatar();
  }

  Future<void> _loadAvatar() async {
    final saved = await _avatarService.load();
    if (!mounted) return;
    setState(() => _avatar = saved);
  }

  /// Abre el selector de icono. Solo cambia el avatar si el usuario lo confirma.
  Future<void> _changeAvatar() async {
    final selection = await showAvatarPicker(context, _avatar);
    if (selection == null) return;
    await _avatarService.save(selection);
    if (!mounted) return;
    setState(() => _avatar = selection);
  }

  Future<void> _openLevel(int level) async {
    if (level > _unlockedLevel) return;
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (_) => GameScreen(level: level, mode: _mode),
        fullscreenDialog: false,
      ),
    );
    if (!mounted) return;
    // El juego ya guardó la partida en el servidor; aquí solo se refresca.
    final updated = await _authService.getCurrentUser();
    if (!mounted) return;
    if (updated != null) {
      setState(() {
        _unlockedLevel = updated.unlockedLevel;
        _bestScores = Map<int, int>.from(updated.bestScores);
      });
    }
    if (result != null && result['won'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            level < 3
                ? '¡Nivel $level completado! Nivel ${level + 1} desbloqueado'
                : '¡Nivel máximo completado!',
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Memory Honduras',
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
                    _buildGreeting(),
                    const SizedBox(height: 20),
                    _buildModeSelector(),
                    _modePreview(),
                    const SizedBox(height: 22),
                    const SectionTitle(
                      icon: Icons.flag_rounded,
                      text: 'Selecciona un nivel',
                    ),
                    const SizedBox(height: 14),
                    ...LevelConfig.levels.map(_buildLevelCard),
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

  /// Saludo corto con el avance. El detalle de estadísticas está en Perfil.
  Widget _buildGreeting() {
    final completed = _bestScores.values.where((v) => v > 0).length;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.hero,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.blue.withValues(alpha: 0.30),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: _changeAvatar,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.gold,
                  ),
                  child: ProfileAvatar(selection: _avatar, radius: 24),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '¡Bienvenido!',
                      style: TextStyle(
                        color: Color(0xFFD6E4FF),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$completed/3',
                style: const TextStyle(
                  color: AppColors.gold,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: completed / 3,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.gold),
            ),
          ),
        ],
      ),
    );
  }

  /// Muestra algunas cartas del modo elegido, para que se vea el arte.
  Widget _modePreview() {
    final isSymbols = _mode == GameMode.simbolos;
    final list = (isSymbols ? HonduranSymbols.all : HonduranDepartments.all)
        .take(6)
        .toList();
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: list.map((s) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              s.image,
              width: 44,
              height: 44,
              fit: isSymbols ? BoxFit.cover : BoxFit.contain,
              errorBuilder: (_, _, _) => const SizedBox(
                width: 44,
                height: 44,
                child: Icon(Icons.image_not_supported_outlined),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLevelCard(LevelConfig config) {
    final unlocked = config.level <= _unlockedLevel;
    final best = _bestScores[config.level] ?? 0;
    final accent = unlocked
        ? _styleFor(config.level).accent
        : const Color(0xFF90A4AE);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: unlocked ? 0.14 : 0.04),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: unlocked ? () => _openLevel(config.level) : null,
            borderRadius: BorderRadius.circular(20),
            child: Ink(
              decoration: BoxDecoration(
                color: unlocked ? Colors.white : const Color(0xFFF1F4F8),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: unlocked
                      ? accent.withValues(alpha: 0.45)
                      : AppColors.line,
                  width: 1.5,
                ),
              ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: unlocked
                          ? LinearGradient(
                              colors: [accent, accent.withValues(alpha: 0.7)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: unlocked ? null : const Color(0xFFCFD8DC),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: unlocked
                          ? Text(
                              '${config.level}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                              ),
                            )
                          : const Icon(
                              Icons.lock_rounded,
                              color: Colors.white,
                              size: 30,
                            ),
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
                                config.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 17,
                                  color: unlocked
                                      ? AppColors.ink
                                      : const Color(0xFF78909C),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            InfoPill(text: 'Nivel ${config.level}', color: accent),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          unlocked
                              ? config.description
                              : 'Completa el nivel anterior para desbloquearlo',
                          style: TextStyle(
                            color: unlocked
                                ? AppColors.muted
                                : const Color(0xFF90A4AE),
                            fontSize: 12.8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            InfoPill(
                              icon: Icons.timer_rounded,
                              text: '${config.timeSeconds}s',
                              color: accent,
                            ),
                            InfoPill(
                              icon: Icons.style_rounded,
                              text: '${config.pairs} pares',
                              color: accent,
                            ),
                            if (unlocked && best > 0)
                              InfoPill(
                                icon: Icons.star_rounded,
                                text: '$best pts',
                                color: const Color(0xFFB8860B),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    unlocked
                        ? Icons.play_circle_fill_rounded
                        : Icons.lock_outline_rounded,
                    color: accent,
                    size: 32,
                  ),
                ],
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildModeSelector() {
    Widget chip(GameMode mode, IconData icon, String label, String sub) {
      final selected = _mode == mode;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _mode = mode),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
            decoration: BoxDecoration(
              gradient: selected ? AppColors.hero : null,
              color: selected ? null : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected ? AppColors.gold : AppColors.line,
                width: selected ? 2 : 1.5,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: AppColors.blue.withValues(alpha: 0.28),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              children: [
                Icon(
                  icon,
                  color: selected ? AppColors.gold : AppColors.blueLight,
                  size: 26,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: selected ? Colors.white : AppColors.ink,
                  ),
                ),
                Text(
                  sub,
                  style: TextStyle(
                    fontSize: 11,
                    color: selected ? const Color(0xFFD6E4FF) : AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          icon: Icons.sports_esports_rounded,
          text: 'Modo de juego',
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            chip(
              GameMode.simbolos,
              Icons.flag_rounded,
              'Símbolos patrios',
              '13 símbolos',
            ),
            const SizedBox(width: 12),
            chip(
              GameMode.departamentos,
              Icons.map_rounded,
              'Departamentos',
              '18 departamentos',
            ),
          ],
        ),
      ],
    );
  }
}
