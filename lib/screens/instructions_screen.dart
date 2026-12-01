import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/intro_service.dart';
import '../widgets/ui_kit.dart';
import 'main_shell.dart';

/// Guía corta de cómo se juega. Se muestra solo la primera vez que el jugador
/// entra; después se puede volver a ver desde Perfil.
class InstructionsScreen extends StatelessWidget {
  /// Usuario que inició sesión. Se pasa a la pantalla principal.
  final UserModel? user;

  /// Si se abre desde Perfil, al terminar solo se regresa.
  final bool fromProfile;

  const InstructionsScreen({super.key, this.user, this.fromProfile = false});

  Future<void> _start(BuildContext context) async {
    if (fromProfile) {
      Navigator.of(context).pop();
      return;
    }
    await IntroService.markSeen(user?.username ?? '');
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => MainShell(user: user)),
    );
  }

  @override
  Widget build(BuildContext context) {
    const steps = <_Step>[
      _Step(
        Icons.touch_app_rounded,
        'Voltea dos cartas',
        'Toca una carta y luego otra para buscar su par.',
      ),
      _Step(
        Icons.lightbulb_rounded,
        'Aprende de Honduras',
        'Cada par que encuentras te cuenta un dato curioso.',
      ),
      _Step(
        Icons.timer_rounded,
        'Gana al tiempo',
        'Completa todos los pares antes de que termine el reloj.',
      ),
      _Step(
        Icons.star_rounded,
        'Suma puntos y estrellas',
        'Más rápido y con menos movidas, más puntos.',
      ),
    ];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: fromProfile
          ? AppBar(
              title: const Text(
                'Cómo se juega',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              backgroundColor: AppColors.blue,
              foregroundColor: Colors.white,
              elevation: 0,
            )
          : null,
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!fromProfile) ...[
                      const Text('🇭🇳', style: TextStyle(fontSize: 54)),
                      const SizedBox(height: 8),
                      const Text(
                        'Memory Honduras',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: AppColors.blue,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Juega y aprende de tu país',
                        style: TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 22),
                    ],
                    AppCard(
                      child: Column(
                        children: steps.map((s) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.sky,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(s.icon, color: AppColors.blue),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                      Text(
                                        s.description,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.muted,
                                          height: 1.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 22),
                    GradientButton(
                      label: fromProfile ? 'Entendido' : '¡Empezar a jugar!',
                      icon: Icons.play_arrow_rounded,
                      onPressed: () => _start(context),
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
}

class _Step {
  final IconData icon;
  final String title;
  final String description;
  const _Step(this.icon, this.title, this.description);
}
