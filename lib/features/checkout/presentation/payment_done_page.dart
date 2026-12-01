import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../core/formatters.dart';
import '../../orders/presentation/orders_bloc.dart';
import '../../tracking/presentation/live_order_bloc.dart';

/// Pantalla `#s-done`: círculo verde animado (`.okring`), resumen y transición a la parrilla.
class PaymentDonePage extends StatefulWidget {
  const PaymentDonePage({super.key});

  @override
  State<PaymentDonePage> createState() => _PaymentDonePageState();
}

class _PaymentDonePageState extends State<PaymentDonePage>
    with TickerProviderStateMixin {
  late final AnimationController _drawCtrl;
  late final AnimationController _exitCtrl;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _drawCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();

    _exitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 440),
    );

    _timer = Timer(const Duration(milliseconds: 1700), () {
      if (!mounted) return;
      _exitCtrl.forward().then((_) {
        if (mounted) {
          context.go('/track');
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _drawCtrl.dispose();
    _exitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    final liveOrder = context.watch<LiveOrderBloc>().state.activeOrder ??
        context.watch<OrdersBloc>().state.orders.first;

    return Scaffold(
      backgroundColor: cd.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: AnimatedBuilder(
              animation: _exitCtrl,
              builder: (context, child) {
                final t = Curves.easeInCubic.transform(_exitCtrl.value);
                return Opacity(
                  opacity: 1.0 - t,
                  child: Transform.scale(
                    scale: 1.0 - 0.78 * t,
                    child: child,
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _drawCtrl,
                      builder: (context, _) {
                        final circleProgress = CurvedAnimation(
                          parent: _drawCtrl,
                          curve: const Interval(
                            0.0,
                            0.72,
                            curve: Cubic(0.3, 1, 0.4, 1),
                          ),
                        ).value;
                        final checkProgress = CurvedAnimation(
                          parent: _drawCtrl,
                          curve: const Interval(
                            0.55,
                            1.0,
                            curve: Cubic(0.3, 1, 0.4, 1),
                          ),
                        ).value;
                        return CustomPaint(
                          size: const Size(96, 96),
                          painter: _OkRingPainter(
                            color: cd.okRing,
                            circleProgress: circleProgress,
                            checkProgress: checkProgress,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Pago exitoso',
                      textAlign: TextAlign.center,
                      style: cd.style(19, FontWeight.w700),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'S/ ${CdFormatters.sol(liveOrder.total)} pagados · Pedido ${liveOrder.code}',
                      textAlign: TextAlign.center,
                      style: cd.style(13, FontWeight.w400, cd.ink2),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '1 pedido camino a la parrilla',
                      textAlign: TextAlign.center,
                      style: cd.style(13, FontWeight.w400, cd.ink3),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 62,
            child: AnimatedBuilder(
              animation: _exitCtrl,
              builder: (context, child) => Opacity(
                opacity: 1.0 - _exitCtrl.value,
                child: child,
              ),
              child: Text(
                'Encendiendo la parrilla…',
                textAlign: TextAlign.center,
                style: cd.style(12, FontWeight.w400, cd.ink3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OkRingPainter extends CustomPainter {
  const _OkRingPainter({
    required this.color,
    required this.circleProgress,
    required this.checkProgress,
  });

  final Color color;
  final double circleProgress;
  final double checkProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 100.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0 * scale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final circlePath = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(50 * scale, 50 * scale),
          radius: 46 * scale,
        ),
      );
    for (final metric in circlePath.computeMetrics()) {
      canvas.drawPath(
        metric.extractPath(0, metric.length * circleProgress),
        paint,
      );
    }

    if (checkProgress > 0) {
      final checkPath = Path()
        ..moveTo(30 * scale, 51 * scale)
        ..lineTo(43 * scale, 64 * scale)
        ..lineTo(70 * scale, 37 * scale);
      for (final metric in checkPath.computeMetrics()) {
        canvas.drawPath(
          metric.extractPath(0, metric.length * checkProgress),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_OkRingPainter oldDelegate) =>
      oldDelegate.circleProgress != circleProgress ||
      oldDelegate.checkProgress != checkProgress;
}
