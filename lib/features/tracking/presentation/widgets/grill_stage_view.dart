import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../app/theme.dart';
import '../../../../domain/models/burger_product.dart';
import '../../../../domain/models/order.dart';
import '../../../../shared/icons/cd_icon.dart';

/// Escenario vivo de La Parrilla (`.gr`, `.gr-fire`, `.gr-smoke`, `.gr-dial`, `.gr-box`, `.gr-map`).
class GrillStageView extends StatefulWidget {
  const GrillStageView({
    super.key,
    required this.stage,
    required this.product,
    required this.dialText,
  });

  final OrderStageInfo stage;
  final BurgerProduct product;
  final String dialText;

  @override
  State<GrillStageView> createState() => _GrillStageViewState();
}

class _GrillStageViewState extends State<GrillStageView>
    with TickerProviderStateMixin {
  late final AnimationController _ambientLoop;
  late final AnimationController _boxCtrl;
  late final AnimationController _mapCtrl;

  @override
  void initState() {
    super.initState();
    _ambientLoop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat();

    _boxCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..forward();

    _mapCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5600),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant GrillStageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stage.index != widget.stage.index) {
      if (widget.stage.sceneType == GrillSceneType.boxClosing ||
          widget.stage.sceneType == GrillSceneType.boxDelivered) {
        _boxCtrl.forward(from: 0);
      } else if (widget.stage.sceneType == GrillSceneType.mapRoute) {
        _mapCtrl.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _ambientLoop.dispose();
    _boxCtrl.dispose();
    _mapCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scene = widget.stage.sceneType;
    return SizedBox(
      height: 334,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        alignment: Alignment.center,
        children: [
          // Resplandor radial de fondo (.gr::before)
          if (scene != GrillSceneType.mapRoute)
            Center(
              child: Opacity(
                opacity: scene == GrillSceneType.boxDelivered ? 0.55 : 1.0,
                child: Container(
                  width: 340,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFFFF7A1A).withValues(alpha: 0.22),
                        const Color(0xFFFF7A1A).withValues(alpha: 0.05),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.48, 0.72],
                    ),
                  ),
                ),
              ),
            ),

          // Escena 1 y 2: Foto de la parrilla + brasas + humo + termómetro
          if (scene == GrillSceneType.grillPhoto ||
              scene == GrillSceneType.grillMeatPhoto)
            _buildGrillPhotoScene(context),

          // Escena 3 y 5: La caja 3D que se cierra al empacar y se abre al entregar
          if (scene == GrillSceneType.boxClosing ||
              scene == GrillSceneType.boxDelivered)
            _buildBoxScene(
              context,
              isDelivered: scene == GrillSceneType.boxDelivered,
            ),

          // Escena 4: El mapa de reparto en moto con ruta animada
          if (scene == GrillSceneType.mapRoute) _buildMapScene(context),
        ],
      ),
    );
  }

  Widget _buildGrillPhotoScene(BuildContext context) {
    final cd = context.cd;
    final st = widget.stage;
    final asset = st.imageAsset ?? 'assets/images/s-parrilla.webp';
    final fireOpacity = st.index == 0 ? 0.9 : 1.0;
    final smokeOpacity = st.index == 0 ? 0.45 : 0.85;
    final glowScale = st.index == 0 ? 0.6 : 1.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Stack(
          alignment: Alignment.center,
          children: [
            // Foto de la parrilla con transición suave
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 420),
              switchInCurve: const Cubic(0.3, 1.1, 0.4, 1.0),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.94, end: 1.0).animate(anim),
                  child: child,
                ),
              ),
              child: Image.asset(
                asset,
                key: ValueKey<String>(asset),
                fit: BoxFit.contain,
                height: h,
              ),
            ),
            // Brasas vivas + humo sobre la parrilla
            AnimatedBuilder(
              animation: _ambientLoop,
              builder: (context, _) {
                return CustomPaint(
                  size: Size(w, h),
                  painter: _GrillEffectsPainter(
                    progress: _ambientLoop.value,
                    fireY: st.fireY,
                    smokeY: st.smokeY,
                    fireOpacity: fireOpacity,
                    smokeOpacity: smokeOpacity,
                    glowScale: glowScale,
                  ),
                );
              },
            ),
            // Termómetro (.gr-dial)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 500),
              curve: const Cubic(0.3, 1, 0.4, 1),
              top: h * st.dialY,
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: const Color(0xED0C0908),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.65),
                      blurRadius: 24,
                      offset: const Offset(0, 14),
                      spreadRadius: -12,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  widget.dialText,
                  style: cd.style(20, FontWeight.w700, cd.ember, 0.5),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBoxScene(BuildContext context, {required bool isDelivered}) {
    final cd = context.cd;

    return Center(
      child: SizedBox(
        width: 330,
        height: 300,
        child: AnimatedBuilder(
          animation: Listenable.merge([_boxCtrl, _ambientLoop]),
          builder: (context, _) {
            final t = _boxCtrl.value;

            // Animaciones de tapa, hamburguesa, sello y check
            double lidDy;
            double lidAngle;
            double burgerDy;
            double burgerScale;
            double sealScaleY;
            double sealOpacity;
            double textOpacity;
            double okScale;
            double okOpacity;
            double steamOpacity = 0.0;
            double steamDy = 0.0;

            if (!isDelivered) {
              // .gr.caja (cerrando)
              final lidT = const Interval(
                0.18,
                0.75,
                curve: Cubic(0.3, 1.3, 0.45, 1),
              ).transform(t);
              lidDy = lerpDouble(-115, 0, lidT)!;
              lidAngle = lerpDouble(-7 * math.pi / 180, 0, lidT)!;

              final burgerT = const Interval(
                0.18,
                0.68,
                curve: Cubic(0.4, 0, 0.3, 1),
              ).transform(t);
              burgerDy = lerpDouble(0, 14, burgerT)!;
              burgerScale = lerpDouble(1.0, 0.9, burgerT)!;

              sealScaleY = const Interval(
                0.65,
                0.92,
                curve: Cubic(0.3, 1, 0.4, 1),
              ).transform(t);
              sealOpacity = 1.0;

              textOpacity = const Interval(
                0.80,
                1.0,
                curve: Curves.easeOut,
              ).transform(t).clamp(0.0, 1.0);

              okScale = 0.4;
              okOpacity = 0.0;
            } else {
              // .gr.entregado (abriéndose)
              final lidT = const Interval(
                0.10,
                0.65,
                curve: Cubic(0.3, 1.1, 0.4, 1),
              ).transform(t);
              lidDy = lerpDouble(0, -104, lidT)!;
              lidAngle = lerpDouble(0, -7 * math.pi / 180, lidT)!;

              final burgerT = const Interval(
                0.28,
                0.75,
                curve: Cubic(0.3, 1.2, 0.45, 1),
              ).transform(t);
              burgerDy = lerpDouble(14, -4, burgerT)!;
              burgerScale = lerpDouble(0.9, 1.06, burgerT)!;

              sealScaleY = 1.0;
              sealOpacity = 0.25;
              textOpacity = 1.0;

              final okT = const Interval(
                0.55,
                0.95,
                curve: Cubic(0.3, 1.5, 0.5, 1),
              ).transform(t);
              okScale = lerpDouble(0.4, 1.0, okT)!;
              okOpacity = okT.clamp(0.0, 1.0);

              if (t > 0.55) {
                final sLoop = (math.sin(_ambientLoop.value * 2 * math.pi) + 1) / 2;
                steamOpacity = 0.75 * sLoop;
                steamDy = lerpDouble(10, -14, sLoop)!;
              }
            }

            return Stack(
              clipBehavior: Clip.none,
              children: [
                // .bx-rim
                Positioned(
                  left: 38,
                  right: 38,
                  bottom: 126,
                  height: 28,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E0D0D),
                      borderRadius: BorderRadius.circular(5),
                      border: Border(
                        top: BorderSide(
                          color: Colors.white.withValues(alpha: 0.07),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
                // .bx-steam
                if (steamOpacity > 0.01)
                  Positioned(
                    left: 90,
                    bottom: 132 - steamDy,
                    width: 150,
                    height: 130,
                    child: Opacity(
                      opacity: steamOpacity,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: Alignment.bottomCenter,
                            radius: 0.85,
                            colors: [
                              Colors.white.withValues(alpha: 0.24),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                // .bx-burger
                Positioned(
                  left: 89,
                  bottom: 92 - burgerDy,
                  width: 152,
                  height: 145,
                  child: Transform.scale(
                    scale: burgerScale,
                    alignment: Alignment.bottomCenter,
                    child: Image.asset(
                      widget.product.tallPhotoAsset,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Image.asset(
                        widget.product.photoAsset,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                // .bx-tray
                Positioned(
                  left: 28,
                  right: 28,
                  bottom: 20,
                  height: 112,
                  child: CustomPaint(
                    painter: _BoxTrayPainter(),
                  ),
                ),
                // .bx-lid
                Positioned(
                  left: 0,
                  right: 0,
                  top: 62 + lidDy,
                  height: 122,
                  child: Transform.rotate(
                    angle: lidAngle,
                    alignment: Alignment.bottomCenter,
                    child: CustomPaint(
                      painter: _BoxLidPainter(
                        accColor: cd.acc,
                        acc2Color: cd.acc2,
                        sealScaleY: sealScaleY,
                        sealOpacity: sealOpacity,
                      ),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 44,
                            child: Center(
                              child: Opacity(
                                opacity: textOpacity,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 3.6),
                                  child: Text(
                                    'CANDELA',
                                    style: cd.style(
                                      12,
                                      FontWeight.w700,
                                      Colors.white,
                                      3.6,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 78,
                            child: Center(
                              child: Opacity(
                                opacity: textOpacity,
                                child: Text(
                                  'HECHA A LA PARRILLA',
                                  style: cd.style(
                                    8.5,
                                    FontWeight.w600,
                                    Colors.white.withValues(alpha: 0.42),
                                    2.0,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // .bx-ok
                if (okOpacity > 0.01)
                  Positioned(
                    right: 34,
                    top: 146,
                    child: Opacity(
                      opacity: okOpacity,
                      child: Transform.scale(
                        scale: okScale,
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: cd.ok,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const CdIcon(
                            'i-check',
                            size: 28,
                            stroke: 3,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMapScene(BuildContext context) {
    final cd = context.cd;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: cd.softRing,
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;

            return AnimatedBuilder(
              animation: Listenable.merge([_mapCtrl, _ambientLoop]),
              builder: (context, _) {
                final rideProgress =
                    Curves.easeInOut.transform(_mapCtrl.value) * 0.77;
                final motoOffset = _pointAlongMotoRoute(w, h, rideProgress);
                final pulseT =
                    (math.sin(_ambientLoop.value * 4 * math.pi) + 1) / 2;

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    // Mapa base (a-ruta)
                    const CdIcon(
                      'a-ruta',
                      fit: BoxFit.cover,
                    ),
                    // Ruta animada (.mp-route)
                    CustomPaint(
                      size: Size(w, h),
                      painter: _MapRoutePainter(
                        progress: rideProgress,
                        accColor: cd.acc,
                      ),
                    ),
                    // .mp-end (84%, 13%)
                    Positioned(
                      left: w * 0.84 - 17,
                      top: h * 0.13 - 17,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: cd.card,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.14),
                            width: 2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: CdIcon('i-home', size: 16, color: cd.ink),
                      ),
                    ),
                    // .mp-moto
                    Positioned(
                      left: motoOffset.dx - 20,
                      top: motoOffset.dy - 20,
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            Transform.scale(
                              scale: 0.9 + 0.35 * pulseT,
                              child: Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: cd.acc.withValues(
                                    alpha: 0.35 * (1 - pulseT * 0.5),
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: cd.acc,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: cd.acc.withValues(alpha: 0.95),
                                    blurRadius: 22,
                                    offset: const Offset(0, 10),
                                    spreadRadius: -8,
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: const CdIcon(
                                'i-moto',
                                size: 21,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // .gr-dial en mapa (top: 15%, 66x66)
                    Positioned(
                      left: w / 2 - 33,
                      top: h * 0.15 - 33,
                      child: Container(
                        width: 66,
                        height: 66,
                        decoration: BoxDecoration(
                          color: const Color(0xEB0C0908),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                            width: 3,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          widget.dialText,
                          style: cd.style(16, FontWeight.w700, cd.ember),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Offset _pointAlongMotoRoute(double w, double h, double fraction) {
    final sx = w / 400.0;
    final sy = h / 300.0;
    final pts = <Offset>[
      Offset(58 * sx, 252 * sy),
      Offset(58 * sx, 126 * sy),
      Offset(206 * sx, 126 * sy),
      Offset(206 * sx, 40 * sy),
      Offset(336 * sx, 40 * sy),
    ];
    final segLengths = <double>[];
    var totalLen = 0.0;
    for (var i = 0; i < pts.length - 1; i++) {
      final len = (pts[i + 1] - pts[i]).distance;
      segLengths.add(len);
      totalLen += len;
    }
    var target = totalLen * fraction.clamp(0.0, 1.0);
    for (var i = 0; i < segLengths.length; i++) {
      if (target <= segLengths[i]) {
        final t = segLengths[i] == 0 ? 0.0 : target / segLengths[i];
        return Offset.lerp(pts[i], pts[i + 1], t)!;
      }
      target -= segLengths[i];
    }
    return pts.last;
  }
}

class _GrillEffectsPainter extends CustomPainter {
  const _GrillEffectsPainter({
    required this.progress,
    required this.fireY,
    required this.smokeY,
    required this.fireOpacity,
    required this.smokeOpacity,
    required this.glowScale,
  });

  final double progress;
  final double fireY;
  final double smokeY;
  final double fireOpacity;
  final double smokeOpacity;
  final double glowScale;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final imgW = math.min(size.width * 0.78, 290.0);
    final imgH = size.height * 0.92;
    final imgLeft = cx - imgW / 2;
    final imgTop = (size.height - imgH) / 2;

    // 1. .gr-glow (resplandor cálido en la rejilla)
    final pulse = 0.75 + 0.25 * math.sin(progress * 2 * math.pi * 2);
    final glowRect = Rect.fromCenter(
      center: Offset(cx, imgTop + imgH * 0.66),
      width: imgW * 0.62,
      height: imgH * 0.22,
    );
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFF7A1A)
              .withValues(alpha: (0.55 * glowScale * pulse).clamp(0.0, 1.0)),
          Colors.transparent,
        ],
      ).createShader(glowRect);
    canvas.drawOval(glowRect, glowPaint);

    // 2. .gr-fire (5 lenguas de brasa que laten)
    if (fireOpacity > 0.01) {
      const emberPositions = [0.0, 0.20, 0.40, 0.60, 0.78];
      final fireBaseY = imgTop + imgH * fireY;
      final fireW = imgW * 0.70;
      final fireLeft = imgLeft + imgW * 0.15;
      final emberW = fireW * 0.26;
      final emberH = imgH * 0.17;

      for (var i = 0; i < emberPositions.length; i++) {
        final phase = (progress * 3.5 + i * 0.23) % 1.0;
        final wave = math.sin(phase * 2 * math.pi);
        final scaleY = 0.78 + 0.35 * ((wave + 1) / 2);
        final op = (0.55 + 0.45 * ((wave + 1) / 2)) * fireOpacity;

        final ex = fireLeft + fireW * emberPositions[i] + emberW / 2;
        final rect = Rect.fromCenter(
          center: Offset(ex, fireBaseY - (emberH * scaleY) * 0.35),
          width: emberW,
          height: emberH * scaleY,
        );
        final emberPaint = Paint()
          ..shader = RadialGradient(
            center: const Alignment(0, 0.65),
            radius: 0.75,
            colors: [
              const Color(0xFFFFD678).withValues(alpha: 0.90 * op),
              const Color(0xFFFF8A24).withValues(alpha: 0.55 * op),
              const Color(0xFFF2532B).withValues(alpha: 0.12 * op),
              Colors.transparent,
            ],
            stops: const [0.0, 0.42, 0.72, 1.0],
          ).createShader(rect);
        canvas.drawOval(rect, emberPaint);
      }
    }

    // 3. .gr-smoke (3 columnas suaves de humo que suben)
    if (smokeOpacity > 0.01) {
      final smokeH = imgH * smokeY;
      final smokeXs = [
        imgLeft + imgW * 0.35,
        imgLeft + imgW * 0.51,
        imgLeft + imgW * 0.66,
      ];
      for (var i = 0; i < smokeXs.length; i++) {
        final sPhase = (progress + i * 0.33) % 1.0;
        final op = (sPhase < 0.2
                ? (sPhase / 0.2) * 0.42
                : (1.0 - (sPhase - 0.2) / 0.8) * 0.42) *
            smokeOpacity;
        if (op <= 0.01) continue;

        final dy = lerpDouble(24, -52, sPhase)!;
        final sx = smokeXs[i];
        final sy = imgTop + smokeH + dy;
        final dir = i.isEven ? 1.0 : -1.0;

        final path = Path()
          ..moveTo(sx, sy)
          ..quadraticBezierTo(
            sx - 16 * dir,
            sy - smokeH * 0.32,
            sx + 5 * dir,
            sy - smokeH * 0.58,
          )
          ..quadraticBezierTo(
            sx + 20 * dir,
            sy - smokeH * 0.82,
            sx + 2 * dir,
            sy - smokeH,
          );

        final smokePaint = Paint()
          ..color = const Color(0xFFD7D2CC).withValues(alpha: op.clamp(0.0, 1.0))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10 + 4 * sPhase
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

        canvas.drawPath(path, smokePaint);
      }
    }
  }

  @override
  bool shouldRepaint(_GrillEffectsPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.fireOpacity != fireOpacity ||
      oldDelegate.smokeOpacity != smokeOpacity;
}

class _BoxTrayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width * 0.94, size.height)
      ..lineTo(size.width * 0.06, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1E1C1C), Color(0xFF121010)],
      ).createShader(Offset.zero & size);

    canvas.drawPath(path, fillPaint);

    // Borde superior brillante
    canvas.drawLine(
      Offset.zero,
      Offset(size.width, 0),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.08)
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_BoxTrayPainter oldDelegate) => false;
}

class _BoxLidPainter extends CustomPainter {
  const _BoxLidPainter({
    required this.accColor,
    required this.acc2Color,
    required this.sealScaleY,
    required this.sealOpacity,
  });

  final Color accColor;
  final Color acc2Color;
  final double sealScaleY;
  final double sealOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    // .bx-top (left: 54, right: 54, top: 0, height: 44)
    final topW = size.width - 108;
    const topLeft = 54.0;
    const topH = 44.0;
    final topPath = Path()
      ..moveTo(topLeft + topW * 0.14, 0)
      ..lineTo(topLeft + topW * 0.86, 0)
      ..lineTo(topLeft + topW, topH)
      ..lineTo(topLeft, topH)
      ..close();

    canvas.drawPath(
      topPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF242121), Color(0xFF171414)],
        ).createShader(const Rect.fromLTWH(topLeft, 0, 222, topH)),
    );

    // .bx-face (left: 22, right: 22, top: 42, height: 80)
    const faceLeft = 22.0;
    final faceW = size.width - 44;
    const faceTop = 42.0;
    const faceH = 80.0;
    final facePath = Path()
      ..moveTo(faceLeft + faceW * 0.04, faceTop)
      ..lineTo(faceLeft + faceW * 0.96, faceTop)
      ..lineTo(faceLeft + faceW, faceTop + faceH)
      ..lineTo(faceLeft, faceTop + faceH)
      ..close();

    canvas.drawPath(
      facePath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1C1919), Color(0xFF0F0D0D)],
        ).createShader(Rect.fromLTWH(faceLeft, faceTop, faceW, faceH)),
    );

    // Línea de luz superior en .bx-face
    canvas.drawLine(
      Offset(faceLeft + faceW * 0.04, faceTop),
      Offset(faceLeft + faceW * 0.96, faceTop),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.1)
        ..strokeWidth = 1,
    );

    // .bx-seal (cinta naranja central de 26px de ancho)
    if (sealScaleY > 0.01 && sealOpacity > 0.01) {
      final sealRect = Rect.fromLTWH(
        size.width / 2 - 13,
        faceTop,
        26,
        faceH * sealScaleY,
      );
      canvas.drawRect(
        sealRect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              acc2Color.withValues(alpha: sealOpacity),
              accColor.withValues(alpha: sealOpacity),
            ],
          ).createShader(sealRect),
      );
    }
  }

  @override
  bool shouldRepaint(_BoxLidPainter oldDelegate) =>
      oldDelegate.sealScaleY != sealScaleY ||
      oldDelegate.sealOpacity != sealOpacity;
}

class _MapRoutePainter extends CustomPainter {
  const _MapRoutePainter({
    required this.progress,
    required this.accColor,
  });

  final double progress;
  final Color accColor;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 400.0;
    final sy = size.height / 300.0;

    final route = Path()
      ..moveTo(58 * sx, 252 * sy)
      ..lineTo(58 * sx, 126 * sy)
      ..lineTo(206 * sx, 126 * sy)
      ..lineTo(206 * sx, 40 * sy)
      ..lineTo(336 * sx, 40 * sy);

    final trackPaint = Paint()
      ..color = const Color(0xFF3A2A24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7 * sx
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final activePaint = Paint()
      ..color = accColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7 * sx
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(route, trackPaint);

    for (final metric in route.computeMetrics()) {
      canvas.drawPath(
        metric.extractPath(0, metric.length * progress.clamp(0.0, 1.0)),
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(_MapRoutePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
