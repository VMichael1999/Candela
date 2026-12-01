import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../app/theme.dart';

/// Fondo de Splash y Bienvenida con halo radial que late (`.sp-halo`) y brasas que suben (`.sp-spark`).
class CdSparksHalo extends StatefulWidget {
  const CdSparksHalo({
    super.key,
    this.sparkCount = 18,
  });

  final int sparkCount;

  @override
  State<CdSparksHalo> createState() => _CdSparksHaloState();
}

class _CdSparksHaloState extends State<CdSparksHalo>
    with TickerProviderStateMixin {
  late final AnimationController _haloController;
  late final AnimationController _sparksController;
  late final List<_SparkSpec> _sparks;

  @override
  void initState() {
    super.initState();
    _haloController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat(reverse: true);

    _sparksController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat();

    final rng = math.Random(42);
    _sparks = List.generate(widget.sparkCount, (i) {
      return _SparkSpec(
        xFraction: 0.06 + rng.nextDouble() * 0.88,
        size: 2.0 + rng.nextDouble() * 3.0,
        riseHeight: 340.0 + rng.nextDouble() * 280.0,
        driftX: -44.0 + rng.nextDouble() * 88.0,
        phaseOffset: rng.nextDouble(),
        speedFactor: 0.75 + rng.nextDouble() * 0.5,
      );
    });
  }

  @override
  void dispose() {
    _haloController.dispose();
    _sparksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          // .sp-halo
          AnimatedBuilder(
            animation: _haloController,
            builder: (context, _) {
              final t = Curves.easeInOut.transform(_haloController.value);
              final scale = 0.94 + 0.12 * t;
              final opacity = 0.8 + 0.2 * t;
              return Positioned(
                left: -90,
                right: -90,
                bottom: -120,
                height: 620,
                child: Opacity(
                  opacity: opacity,
                  child: Transform.scale(
                    scale: scale,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            cd.acc.withValues(alpha: 0.30),
                            cd.acc.withValues(alpha: 0.07),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.46, 0.68],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          // .sp-spark
          AnimatedBuilder(
            animation: _sparksController,
            builder: (context, _) {
              return CustomPaint(
                painter: _SparksPainter(
                  progress: _sparksController.value,
                  sparks: _sparks,
                  color: cd.ember,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SparkSpec {
  const _SparkSpec({
    required this.xFraction,
    required this.size,
    required this.riseHeight,
    required this.driftX,
    required this.phaseOffset,
    required this.speedFactor,
  });

  final double xFraction;
  final double size;
  final double riseHeight;
  final double driftX;
  final double phaseOffset;
  final double speedFactor;
}

class _SparksPainter extends CustomPainter {
  const _SparksPainter({
    required this.progress,
    required this.sparks,
    required this.color,
  });

  final double progress;
  final List<_SparkSpec> sparks;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final s in sparks) {
      final raw = ((progress * s.speedFactor) + s.phaseOffset) % 1.0;
      final opacity = raw < 0.16
          ? (raw / 0.16) * 0.95
          : (1.0 - (raw - 0.16) / 0.84) * 0.95;
      if (opacity <= 0.02) continue;
      final curveT = Curves.easeOut.transform(raw);
      final x = size.width * s.xFraction + s.driftX * curveT;
      final y = size.height - s.riseHeight * curveT;
      final radius = (s.size / 2) * (1.0 - 0.75 * curveT);
      paint.color = color.withValues(alpha: opacity.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(_SparksPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
