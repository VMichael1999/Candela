import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../app/di.dart';
import '../../../app/theme.dart';
import '../../../core/formatters.dart';
import '../../../domain/models/cart_line.dart';
import '../../../domain/use_cases/place_order_use_case.dart';
import '../../cart/presentation/cart_bloc.dart';
import '../../orders/presentation/orders_bloc.dart';
import '../../tracking/presentation/live_order_bloc.dart';
import 'checkout_cubit.dart';

/// Pantalla `#s-paying`: spinner de verificación de pago durante 2000 ms (`payNow()`).
class PayingPage extends StatefulWidget {
  const PayingPage({super.key});

  @override
  State<PayingPage> createState() => _PayingPageState();
}

class _PayingPageState extends State<PayingPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinCtrl;
  Timer? _timer;
  late double _amountToCharge;

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..repeat();

    final cartBloc = context.read<CartBloc>();
    final checkoutCubit = context.read<CheckoutCubit>();
    var lines = cartBloc.state.lines;
    if (lines.isEmpty) {
      lines = const [
        CartLine(
          productId: 'doble',
          sizeId: 'd',
          extraIds: ['tocino'],
          quantity: 1,
        ),
      ];
    }
    _amountToCharge = checkoutCubit.totalFor(lines);

    _timer = Timer(const Duration(milliseconds: 2000), () {
      if (!mounted) return;
      final ordersBloc = context.read<OrdersBloc>();
      final liveOrderBloc = context.read<LiveOrderBloc>();
      final placeOrder = getIt<PlaceOrderUseCase>();

      final nextSeq = ordersBloc.state.sequence + 1;
      final newOrder = placeOrder(
        nextSequence: nextSeq,
        cartLines: lines,
        couponCode: checkoutCubit.state.couponCode,
      );

      ordersBloc.add(OrderCreated(newOrder));
      liveOrderBloc.add(LiveOrderStarted(newOrder));
      cartBloc.add(const CartCleared());
      checkoutCubit.clearCoupon();

      context.go('/done');
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _spinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;

    return Scaffold(
      backgroundColor: cd.bg,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _spinCtrl,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _spinCtrl.value * 2 * math.pi,
                    child: child,
                  );
                },
                child: CustomPaint(
                  size: const Size(66, 66),
                  painter: _SpinRingPainter(
                    trackColor: cd.line,
                    activeColor: cd.acc,
                  ),
                ),
              ),
              const SizedBox(height: 26),
              Text(
                'Verificando el pago',
                textAlign: TextAlign.center,
                style: cd.style(19, FontWeight.w700),
              ),
              const SizedBox(height: 7),
              Text(
                'Cobrando S/ ${CdFormatters.sol(_amountToCharge)} de forma segura',
                textAlign: TextAlign.center,
                style: cd.style(13, FontWeight.w400, cd.ink2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpinRingPainter extends CustomPainter {
  const _SpinRingPainter({
    required this.trackColor,
    required this.activeColor,
  });

  final Color trackColor;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 3.0;
    final rect = Offset.zero & size;
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawOval(rect.deflate(strokeWidth / 2), trackPaint);
    canvas.drawArc(
      rect.deflate(strokeWidth / 2),
      -math.pi / 2,
      math.pi / 2,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(_SpinRingPainter oldDelegate) => false;
}
