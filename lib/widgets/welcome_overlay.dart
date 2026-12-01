import 'package:flutter/material.dart';

import 'confetti.dart';
import 'ui_kit.dart';

/// Mensaje de bienvenida que se muestra al entrar: colorido y breve, con
/// confeti y los colores de la bandera de Honduras.
class WelcomeOverlay extends StatefulWidget {
  final String name;

  const WelcomeOverlay({super.key, required this.name});

  @override
  State<WelcomeOverlay> createState() => _WelcomeOverlayState();
}

class _WelcomeOverlayState extends State<WelcomeOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _flag() {
    const blue = Color(0xFF0073CF);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 120,
        height: 54,
        child: Column(
          children: [
            Expanded(child: Container(color: blue)),
            Expanded(
              child: Container(
                color: Colors.white,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Icon(Icons.star_rounded, color: blue, size: 11),
                    Icon(Icons.star_rounded, color: blue, size: 11),
                    Icon(Icons.star_rounded, color: blue, size: 11),
                    Icon(Icons.star_rounded, color: blue, size: 11),
                    Icon(Icons.star_rounded, color: blue, size: 11),
                  ],
                ),
              ),
            ),
            Expanded(child: Container(color: blue)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.hero),
        child: Stack(
          children: [
            const Positioned.fill(child: Confetti()),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (context, _) {
                    final a = Curves.elasticOut.transform(
                      (_c.value / 0.7).clamp(0.0, 1.0),
                    );
                    final b = Curves.easeOut.transform(
                      ((_c.value - 0.35) / 0.5).clamp(0.0, 1.0),
                    );
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Transform.scale(scale: a, child: _flag()),
                        const SizedBox(height: 26),
                        Opacity(
                          opacity: b,
                          child: Transform.translate(
                            offset: Offset(0, (1 - b) * 16),
                            child: Column(
                              children: [
                                const Text(
                                  '¡Bienvenido!',
                                  style: TextStyle(
                                    color: AppColors.gold,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  widget.name,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 34,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'al juego Memory Honduras',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Juega, aprende y descubre tu país',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Color(0xFFD6E4FF),
                                    fontSize: 14.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
