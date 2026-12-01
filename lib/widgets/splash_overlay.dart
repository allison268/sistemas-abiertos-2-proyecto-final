import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'ui_kit.dart';

/// Animación de inicio: seis cartas caen, se voltean formando tres parejas,
/// se unen en el centro y revelan el escudo del juego con un destello.
/// Se puede saltar tocando la pantalla.
class SplashOverlay extends StatefulWidget {
  final VoidCallback onDone;

  const SplashOverlay({super.key, required this.onDone});

  @override
  State<SplashOverlay> createState() => _SplashOverlayState();
}

class _SplashOverlayState extends State<SplashOverlay>
    with SingleTickerProviderStateMixin {
  static const _symbols = ['🦜', '🦌', '⭐', '⭐', '🦜', '🦌'];
  static const _cardW = 64.0;
  static const _cardH = 84.0;
  static const _gap = 12.0;
  static const _title = 'Memory Honduras';

  late final AnimationController _c;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3800),
    );
    _c.forward().whenComplete(() async {
      await Future.delayed(const Duration(milliseconds: 450));
      _leave();
    });
  }

  void _leave() {
    if (mounted && !_leaving) setState(() => _leaving = true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Progreso (0 a 1) de un tramo de la animación.
  double _seg(double a, double b) => ((_c.value - a) / (b - a)).clamp(0.0, 1.0);

  /// Posición del centro de cada carta dentro del bloque de 3 x 2.
  Offset _cardCenter(int i) {
    final col = i % 3;
    final row = i ~/ 3;
    final w = 3 * _cardW + 2 * _gap;
    final h = 2 * _cardH + _gap;
    return Offset(
      col * (_cardW + _gap) + _cardW / 2 - w / 2,
      row * (_cardH + _gap) + _cardH / 2 - h / 2,
    );
  }

  /// Tramo en el que se voltea cada carta (las parejas se voltean seguidas).
  (double, double) _flipRange(int i) {
    const starts = [0.22, 0.32, 0.42, 0.42, 0.22, 0.32];
    return (starts[i], starts[i] + 0.14);
  }

  Widget _cardBack() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B4DB8), Color(0xFF0A2A80)],
        ),
        border: Border.all(color: AppColors.gold, width: 2),
      ),
      child: Center(
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.gold.withValues(alpha: 0.7),
              width: 1.5,
            ),
          ),
          child: const Icon(Icons.star_rounded, color: AppColors.gold, size: 20),
        ),
      ),
    );
  }

  Widget _cardFace(String symbol, double glow) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
        border: Border.all(
          color: Color.lerp(const Color(0xFFD9E4FA), AppColors.gold, glow)!,
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.75 * glow),
            blurRadius: 18 * glow,
            spreadRadius: 2 * glow,
          ),
        ],
      ),
      child: Center(
        child: Text(symbol, style: const TextStyle(fontSize: 34)),
      ),
    );
  }

  Widget _card(int i) {
    final enter = Curves.easeOutBack.transform(
      _seg(0.02 + i * 0.025, 0.2 + i * 0.025),
    );
    final (fa, fb) = _flipRange(i);
    final flip = Curves.easeInOut.transform(_seg(fa, fb));
    final angle = flip * math.pi;
    final showFace = angle > math.pi / 2;
    // Brillo dorado cuando la pareja ya está formada.
    final glow = (math.sin(_seg(fb, fb + 0.12) * math.pi)).clamp(0.0, 1.0) *
        (1 - _seg(0.58, 0.66));
    // Las cartas se juntan en el centro y desaparecen.
    final merge = Curves.easeInBack.transform(_seg(0.58, 0.72));
    final center = _cardCenter(i);
    final dx = center.dx * (1 - merge);
    final dy = center.dy * (1 - merge) - (1 - enter) * 160;
    final scale = (enter * (1 - merge * 0.85)).clamp(0.0, 1.2);
    final opacity = (1 - _seg(0.66, 0.72)).clamp(0.0, 1.0) * enter.clamp(0.0, 1.0);

    return Transform.translate(
      offset: Offset(dx, dy),
      child: Opacity(
        opacity: opacity,
        child: Transform.scale(
          scale: scale,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(angle),
            child: SizedBox(
              width: _cardW,
              height: _cardH,
              child: showFace
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()..rotateY(math.pi),
                      child: _cardFace(_symbols[i], glow),
                    )
                  : _cardBack(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _logo() {
    final t = Curves.elasticOut.transform(_seg(0.68, 0.9));
    final pulse = 1 + 0.025 * math.sin(_c.value * math.pi * 14) * _seg(0.9, 1.0);
    return Transform.scale(
      scale: t * pulse,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [AppColors.gold, Color(0xFFFFE082)],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.gold.withValues(alpha: 0.55),
              blurRadius: 36,
              spreadRadius: 3,
            ),
          ],
        ),
        child: ClipOval(
          child: Image.asset(
            'lib/splash y icono/icono_app.jpg',
            width: 128,
            height: 128,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox(
              width: 128,
              height: 128,
              child: Icon(Icons.flag_rounded, size: 60),
            ),
          ),
        ),
      ),
    );
  }

  Widget _titleLetters() {
    final letters = _title.split('');
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < letters.length; i++)
            Builder(builder: (_) {
              final p = Curves.easeOutBack.transform(
                _seg(0.78 + i * 0.008, 0.88 + i * 0.008),
              );
              final gold = i >= 7; // "Honduras" en dorado
              return Opacity(
                opacity: p.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, (1 - p) * 22),
                  child: Text(
                    letters[i],
                    style: TextStyle(
                      color: gold ? AppColors.gold : Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                      shadows: const [
                        Shadow(color: Colors.black38, blurRadius: 8),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _leaving ? 0 : 1,
      duration: const Duration(milliseconds: 450),
      onEnd: () {
        if (_leaving) widget.onDone();
      },
      child: Material(
        type: MaterialType.transparency,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _leave,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(gradient: AppColors.hero),
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                final sub = Curves.easeOut.transform(_seg(0.9, 1.0));
                return CustomPaint(
                  painter: _BackdropPainter(
                    t: _c.value,
                    burst: _seg(0.68, 0.95),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 260,
                          height: 240,
                          child: Stack(
                            alignment: Alignment.center,
                            clipBehavior: Clip.none,
                            children: [
                              for (var i = 0; i < 6; i++) _card(i),
                              _logo(),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: _titleLetters(),
                        ),
                        const SizedBox(height: 8),
                        Opacity(
                          opacity: sub,
                          child: const Text(
                            'Juega, aprende y descubre Honduras',
                            style: TextStyle(
                              color: Color(0xFFD6E4FF),
                              fontSize: 15,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        Opacity(
                          opacity: sub,
                          child: SizedBox(
                            width: 150,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: _c.value,
                                minHeight: 5,
                                backgroundColor: Colors.white24,
                                valueColor: const AlwaysStoppedAnimation(
                                  AppColors.gold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Fondo: rayos que giran despacio, estrellas que titilan y una onda dorada
/// que sale del escudo cuando aparece.
class _BackdropPainter extends CustomPainter {
  final double t;
  final double burst;

  _BackdropPainter({required this.t, required this.burst});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 40);
    final reach = size.longestSide;

    // Rayos giratorios.
    final rays = Paint()..color = Colors.white.withValues(alpha: 0.05);
    const count = 16;
    for (var i = 0; i < count; i += 2) {
      final a0 = t * 0.9 + i * (2 * math.pi / count);
      final a1 = a0 + math.pi / count;
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(
          center.dx + reach * math.cos(a0),
          center.dy + reach * math.sin(a0),
        )
        ..lineTo(
          center.dx + reach * math.cos(a1),
          center.dy + reach * math.sin(a1),
        )
        ..close();
      canvas.drawPath(path, rays);
    }

    // Estrellas que titilan (posiciones fijas, sin azar).
    final star = Paint();
    for (var i = 0; i < 34; i++) {
      final x = ((i * 97) % 100) / 100 * size.width;
      final y = ((i * 53 + 17) % 100) / 100 * size.height;
      final tw = 0.5 + 0.5 * math.sin(t * math.pi * 6 + i * 1.7);
      star.color = (i % 3 == 0 ? AppColors.gold : Colors.white).withValues(
        alpha: 0.12 + 0.4 * tw,
      );
      canvas.drawCircle(Offset(x, y), 1.2 + (i % 3) * 0.6, star);
    }

    // Ondas doradas al aparecer el escudo.
    if (burst > 0 && burst < 1) {
      for (var k = 0; k < 2; k++) {
        final p = ((burst - k * 0.15) / (1 - k * 0.15)).clamp(0.0, 1.0);
        if (p <= 0) continue;
        final ring = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4 * (1 - p) + 0.5
          ..color = AppColors.gold.withValues(alpha: 0.6 * (1 - p));
        canvas.drawCircle(center, 70 + p * reach * 0.45, ring);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter old) =>
      old.t != t || old.burst != burst;
}
