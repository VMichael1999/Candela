import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../core/formatters.dart';
import '../../../core/toaster.dart';
import '../../../domain/models/payment_method.dart';
import '../../../shared/icons/cd_icon.dart';
import '../../../shared/widgets/cd_button.dart';
import '../../../shared/widgets/cd_nav_bar.dart';
import '../../../shared/widgets/cd_pressable.dart';
import '../../../shared/widgets/cd_sheet.dart';
import '../../cart/presentation/cart_bloc.dart';
import '../../profile/presentation/user_prefs_cubit.dart';
import 'checkout_cubit.dart';

/// Pantalla `#s-checkout`: selección de medio de pago, dirección, cupón y resumen de cobro.
class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;

    return Scaffold(
      backgroundColor: cd.bg,
      body: BlocBuilder<CartBloc, CartState>(
        builder: (context, cartState) {
          final cartBloc = context.read<CartBloc>();
          return BlocBuilder<CheckoutCubit, CheckoutState>(
            builder: (context, ckState) {
              final ckCubit = context.read<CheckoutCubit>();
              final sub = cartBloc.subtotal;
              final discount = ckCubit.discountFor(cartState.lines);
              final deliv = cartBloc.deliveryFee;
              final total = ckCubit.totalFor(cartState.lines);

              return Stack(
                fit: StackFit.expand,
                children: [
                  SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        const CdNavBar(title: 'Pagar'),
                        Expanded(
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(22, 0, 22, 130),
                            child: BlocBuilder<UserPrefsCubit, UserPrefsState>(
                              builder: (context, prefs) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Medio de pago', style: cd.lbl),
                                    const SizedBox(height: 10),
                                    for (final p in prefs.paymentMethods)
                                      _PaymentCard(
                                        method: p,
                                        selected: prefs.selectedPaymentId == p.id,
                                        onTap: () => context
                                            .read<UserPrefsCubit>()
                                            .selectPayment(p.id),
                                      ),
                                    _DashedActionButton(
                                      icon: 'i-plus',
                                      label: 'Agregar medio de pago',
                                      onTap: () => context
                                          .read<ToastCubit>()
                                          .show(
                                            'Agregar tarjeta queda fuera del prototipo.',
                                          ),
                                    ),
                                    const SizedBox(height: 24),
                                    Text('Dirección de entrega', style: cd.lbl),
                                    const SizedBox(height: 10),
                                    CdPressable(
                                      onTap: () => showAddressSheet(context),
                                      child: Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: cd.card,
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          border: Border.all(color: cd.line),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 38,
                                              height: 38,
                                              decoration: BoxDecoration(
                                                color: cd.soft,
                                                borderRadius:
                                                    BorderRadius.circular(13),
                                              ),
                                              alignment: Alignment.center,
                                              child: CdIcon(
                                                'i-pin',
                                                size: 20,
                                                color: cd.ink,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    prefs.selectedAddress.title,
                                                    style: cd.style(
                                                      14,
                                                      FontWeight.w600,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 1),
                                                  Text(
                                                    prefs.selectedAddress.line,
                                                    style: cd.style(
                                                      11.5,
                                                      FontWeight.w400,
                                                      cd.ink2,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            CdIcon(
                                              'i-chev',
                                              size: 19,
                                              color: cd.ink3,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    Text('Resumen', style: cd.lbl),
                                    const SizedBox(height: 6),
                                    _buildSummaryRow(
                                      context,
                                      label: 'Subtotal',
                                      value: 'S/ ${CdFormatters.sol(sub)}',
                                    ),
                                    _buildSummaryRow(
                                      context,
                                      label:
                                          'Cupón${ckState.hasCoupon ? ' · ${ckState.couponCode}' : ''}',
                                      value: ckState.hasCoupon
                                          ? '−S/ ${CdFormatters.sol(discount)}'
                                          : '—',
                                      valueColor:
                                          ckState.hasCoupon ? cd.ok : cd.ink,
                                    ),
                                    _buildSummaryRow(
                                      context,
                                      label: 'Delivery',
                                      value: 'S/ ${CdFormatters.sol(deliv)}',
                                    ),
                                    _buildSummaryRow(
                                      context,
                                      label: 'Total',
                                      value: 'S/ ${CdFormatters.sol(total)}',
                                      isTotal: true,
                                    ),
                                    const SizedBox(height: 14),
                                    _DashedActionButton(
                                      icon: 'i-tag',
                                      label: ckState.hasCoupon
                                          ? 'Cambiar cupón'
                                          : 'Tengo un cupón',
                                      onTap: () => showCouponSheet(context),
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        CdIcon(
                                          'i-check',
                                          size: 15,
                                          color: cd.ink2,
                                        ),
                                        const SizedBox(width: 7),
                                        Text(
                                          'Pago protegido · entrega en 25–35 min',
                                          style: cd.style(
                                            11.5,
                                            FontWeight.w400,
                                            cd.ink2,
                                          ),
                                        ),
                                      ],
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
                  Positioned(
                    left: 22,
                    right: 22,
                    bottom: 26,
                    child: CdButton(
                      label: 'Pagar S/ ${CdFormatters.sol(total)}',
                      onTap: () => context.push('/paying'),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context, {
    required String label,
    required String value,
    Color? valueColor,
    bool isTotal = false,
  }) {
    final cd = context.cd;
    return Container(
      margin: isTotal ? const EdgeInsets.only(top: 8) : null,
      padding: EdgeInsets.only(
        top: isTotal ? 14 : 9,
        bottom: 9,
      ),
      decoration: isTotal
          ? BoxDecoration(
              border: Border(top: BorderSide(color: cd.line)),
            )
          : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: cd.style(
              isTotal ? 15 : 13.5,
              FontWeight.w400,
              cd.ink2,
            ),
          ),
          Text(
            value,
            style: cd.style(
              isTotal ? 19 : 13.5,
              isTotal ? FontWeight.w700 : FontWeight.w600,
              valueColor ?? cd.ink,
              isTotal ? -0.38 : 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: CdPressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          decoration: BoxDecoration(
            color: selected ? cd.accSoft : cd.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? cd.acc : cd.line,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 30,
                decoration: BoxDecoration(
                  color: cd.soft,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                clipBehavior: Clip.antiAlias,
                child: method.artSymbol != null
                    ? CdIcon(
                        method.artSymbol!,
                        width: 42,
                        height: 30,
                        fit: BoxFit.cover,
                      )
                    : CdIcon(
                        method.iconName ?? 'i-card',
                        size: 20,
                        color: cd.ink,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  method.name,
                  style: cd.style(14, FontWeight.w600),
                ),
              ),
              Text(
                method.maskedNumber,
                style: cd.style(12.5, FontWeight.w400, cd.ink2, 1.75),
              ),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? cd.acc : Colors.transparent,
                  border: Border.all(
                    color: selected ? cd.acc : cd.line,
                    width: 1.6,
                  ),
                ),
                alignment: Alignment.center,
                child: selected
                    ? const CdIcon(
                        'i-check',
                        size: 13,
                        stroke: 3,
                        color: Colors.white,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedActionButton extends StatelessWidget {
  const _DashedActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    return CdPressable(
      onTap: onTap,
      child: CustomPaint(
        painter: _DashedBorderPainter(
          color: cd.line,
          radius: 16,
          strokeWidth: 1.4,
        ),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CdIcon(icon, size: 18, color: cd.ink2),
              const SizedBox(width: 8),
              Text(
                label,
                style: cd.style(13.5, FontWeight.w500, cd.ink2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  final Color color;
  final double radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dashWidth = 6.0;
    const dashSpace = 5.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
