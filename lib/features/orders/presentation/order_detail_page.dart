import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../app/di.dart';
import '../../../app/theme.dart';
import '../../../core/formatters.dart';
import '../../../core/toaster.dart';
import '../../../domain/models/order.dart';
import '../../../domain/repositories/catalog_repository.dart';
import '../../../domain/repositories/order_repository.dart';
import '../../../domain/use_cases/calculate_burger_price_use_case.dart';
import '../../../shared/icons/cd_icon.dart';
import '../../../shared/widgets/cd_burger_art.dart';
import '../../../shared/widgets/cd_button.dart';
import '../../../shared/widgets/cd_nav_bar.dart';
import '../../../shared/widgets/cd_price.dart';
import '../../../shared/widgets/cd_sheet.dart';
import '../../cart/presentation/cart_bloc.dart';
import '../../profile/presentation/user_prefs_cubit.dart';
import '../../tracking/presentation/live_order_bloc.dart';
import 'orders_bloc.dart';

/// Pantalla `#s-order`: detalle del pedido, línea de tiempo vertical, ítems y repetir/seguir pedido.
class OrderDetailPage extends StatefulWidget {
  const OrderDetailPage({
    super.key,
    required this.orderCode,
  });

  final String orderCode;

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseDot;

  @override
  void initState() {
    super.initState();
    _pulseDot = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseDot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    final catalog = getIt<CatalogRepository>();
    final orderRepo = getIt<OrderRepository>();
    final priceCalc = getIt<CalculateBurgerPriceUseCase>();
    final stages = orderRepo.getOrderStages();

    return Scaffold(
      backgroundColor: cd.bg,
      body: BlocBuilder<OrdersBloc, OrdersState>(
        builder: (context, ordersState) {
          return BlocBuilder<LiveOrderBloc, LiveOrderState>(
            builder: (context, liveState) {
              final order = ordersState.findByCode(widget.orderCode) ??
                  (liveState.activeOrder?.code == widget.orderCode
                      ? liveState.activeOrder
                      : null) ??
                  orderRepo.getDemoOrder();
              final matchesActiveLive = liveState.hasLiveOrder &&
                  liveState.activeOrder != null &&
                  (liveState.activeOrder!.code == order.code ||
                      order.code == widget.orderCode);
              final isLive = (order.isLive || matchesActiveLive) &&
                  liveState.hasLiveOrder &&
                  liveState.step < 4;
              final done = !isLive;
              final curStep = isLive ? liveState.step : 4;
              final sub = priceCalc.cartSubtotal(order.lines);

              return Stack(
                fit: StackFit.expand,
                children: [
                  SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        CdNavBar(
                          title: 'Detalle del pedido',
                          onBack: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/home');
                            }
                          },
                          trailing: CdRoundButton(
                            icon: 'i-home',
                            semanticLabel: 'Ir al inicio',
                            onTap: () => context.go('/home'),
                          ),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 130),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // .od-head
                                Container(
                                  margin:
                                      const EdgeInsets.fromLTRB(22, 6, 22, 0),
                                  padding: const EdgeInsets.all(18),
                                  decoration: BoxDecoration(
                                    color: cd.card,
                                    borderRadius: BorderRadius.circular(24),
                                    border: cd.cardRing,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CdIcon(
                                            'i-ticket',
                                            size: 20,
                                            color: cd.ink,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              'Pedido ${order.code}',
                                              style: cd.style(
                                                19,
                                                FontWeight.w700,
                                                cd.ink,
                                                -0.38,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            height: 25,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                            ),
                                            decoration: BoxDecoration(
                                              color: done
                                                  ? cd.okSoft
                                                  : cd.accSoft,
                                              borderRadius:
                                                  BorderRadius.circular(9),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                CdIcon(
                                                  done ? 'i-check' : 'i-fire',
                                                  size: 12,
                                                  color: done ? cd.ok : cd.acc,
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  done
                                                      ? 'Entregado'
                                                      : stages[curStep]
                                                          .shortName,
                                                  style: cd.style(
                                                    11,
                                                    FontWeight.w600,
                                                    done ? cd.ok : cd.acc,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${order.lines.length} ítem${order.lines.length > 1 ? 's' : ''} · Candela Barranco · ${order.whenText}',
                                        style: cd.style(
                                          12.5,
                                          FontWeight.w400,
                                          cd.ink2,
                                        ),
                                      ),
                                      if (order.rating != null) ...[
                                        const SizedBox(height: 10),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 7,
                                          ),
                                          decoration: BoxDecoration(
                                            color: cd.soft,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(color: cd.line),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              for (var i = 1; i <= 5; i++)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                    right: 3,
                                                  ),
                                                  child: CdIcon(
                                                    'i-star',
                                                    size: 13,
                                                    color: i <= order.rating!
                                                        ? cd.acc
                                                        : cd.line,
                                                  ),
                                                ),
                                              const SizedBox(width: 7),
                                              Text(
                                                'Calificaste con ${order.rating} estrella${order.rating! > 1 ? 's' : ''}',
                                                style: cd.style(
                                                  12,
                                                  FontWeight.w600,
                                                  cd.ink,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                      // .tl
                                      Container(
                                        margin: const EdgeInsets.only(top: 16),
                                        padding: const EdgeInsets.only(top: 16),
                                        decoration: BoxDecoration(
                                          border: Border(
                                            top: BorderSide(color: cd.line),
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            for (var i = 0;
                                                i < stages.length;
                                                i++)
                                              _buildTimelineEvent(
                                                context,
                                                stage: stages[i],
                                                isLast: i == stages.length - 1,
                                                isOk: done || i < curStep,
                                                isNow: !done && i == curStep,
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // .od-sec LO QUE PEDISTE
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(22, 22, 22, 0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          left: 2,
                                          bottom: 10,
                                        ),
                                        child: Text(
                                          'LO QUE PEDISTE',
                                          style: cd.style(
                                            11.5,
                                            FontWeight.w600,
                                            cd.ink3,
                                            1.15,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: cd.card,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: cd.cardRing,
                                        ),
                                        child: Column(
                                          children: [
                                            for (final l in order.lines)
                                              _buildOrderLine(
                                                context,
                                                catalog: catalog,
                                                priceCalc: priceCalc,
                                                line: l,
                                              ),
                                            _buildSummaryRow(
                                              context,
                                              label: 'Subtotal',
                                              value:
                                                  'S/ ${CdFormatters.sol(sub)}',
                                            ),
                                            _buildSummaryRow(
                                              context,
                                              label: 'Delivery',
                                              value:
                                                  'S/ ${CdFormatters.sol(catalog.deliveryFee)}',
                                            ),
                                            _buildSummaryRow(
                                              context,
                                              label: 'Total',
                                              value:
                                                  'S/ ${CdFormatters.sol(order.total)}',
                                              isTotal: true,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // .od-sec ENTREGA Y PAGO
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(22, 22, 22, 0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          left: 2,
                                          bottom: 10,
                                        ),
                                        child: Text(
                                          'ENTREGA Y PAGO',
                                          style: cd.style(
                                            11.5,
                                            FontWeight.w600,
                                            cd.ink3,
                                            1.15,
                                          ),
                                        ),
                                      ),
                                      BlocBuilder<UserPrefsCubit,
                                          UserPrefsState>(
                                        builder: (context, prefs) {
                                          return Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: cd.card,
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              border: cd.cardRing,
                                            ),
                                            child: Column(
                                              children: [
                                                _buildFactRow(
                                                  context,
                                                  icon: 'i-pin',
                                                  label: 'Entregado en',
                                                  value: prefs
                                                      .selectedAddress.line,
                                                ),
                                                _buildFactRow(
                                                  context,
                                                  icon: 'i-card',
                                                  label: 'Pagado con',
                                                  value: prefs
                                                      .selectedPayment.name,
                                                ),
                                                _buildFactRow(
                                                  context,
                                                  icon: 'i-clock',
                                                  label: done
                                                      ? 'Entregado'
                                                      : 'Llega',
                                                  value: order.eta,
                                                  isLast: true,
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // #od-dock
                  Positioned(
                    left: 22,
                    right: 22,
                    bottom: 26,
                    child: isLive
                        ? Row(
                            children: [
                              Expanded(
                                flex: 10,
                                child: CdButton(
                                  label: 'Ayuda',
                                  icon: 'i-user',
                                  soft: true,
                                  onTap: () => context.read<ToastCubit>().show(
                                        'Te contactamos por el chat de soporte.',
                                      ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 15,
                                child: CdButton(
                                  label: 'Seguir en vivo',
                                  icon: 'i-fire',
                                  onTap: () => context.go('/track'),
                                ),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                flex: 11,
                                child: order.rating != null
                                    ? CdButton(
                                        label: 'Ir al inicio',
                                        icon: 'i-home',
                                        soft: true,
                                        onTap: () => context.go('/home'),
                                      )
                                    : CdButton(
                                        label: 'Calificar',
                                        icon: 'i-star',
                                        soft: true,
                                        onTap: () => showRatingSheet(
                                          context,
                                          order,
                                        ),
                                      ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 13,
                                child: CdButton(
                                  label: 'Repetir pedido',
                                  icon: 'i-repeat',
                                  onTap: () {
                                    context
                                        .read<CartBloc>()
                                        .add(CartOrderRepeated(order.lines));
                                    context.read<ToastCubit>().show(
                                          'Pedido agregado al carrito.',
                                        );
                                    Future.delayed(
                                      const Duration(milliseconds: 450),
                                      () {
                                        if (context.mounted) {
                                          context.push('/cart');
                                        }
                                      },
                                    );
                                  },
                                ),
                              ),
                            ],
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

  Widget _buildTimelineEvent(
    BuildContext context, {
    required OrderStageInfo stage,
    required bool isLast,
    required bool isOk,
    required bool isNow,
  }) {
    final cd = context.cd;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                if (isOk)
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: cd.acc,
                      shape: BoxShape.circle,
                      border: Border.all(color: cd.acc, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: const CdIcon(
                      'i-check',
                      size: 11,
                      stroke: 3.4,
                      color: Colors.white,
                    ),
                  )
                else if (isNow)
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: cd.card,
                      shape: BoxShape.circle,
                      border: Border.all(color: cd.acc, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: AnimatedBuilder(
                      animation: _pulseDot,
                      builder: (context, _) {
                        final t = _pulseDot.value;
                        return Transform.scale(
                          scale: 0.8 + 0.35 * t,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: cd.acc,
                              shape: BoxShape.circle,
                            ),
                          ),
                        );
                      },
                    ),
                  )
                else
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: cd.card,
                      shape: BoxShape.circle,
                      border: Border.all(color: cd.line, width: 2),
                    ),
                  ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: isOk ? cd.acc : cd.line,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16, top: 1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stage.shortName,
                    style: cd.style(
                      13.5,
                      FontWeight.w600,
                      isNow ? cd.acc : cd.ink,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    isNow ? stage.subtitle : stage.detailSubtitle,
                    style: cd.style(11.5, FontWeight.w400, cd.ink2),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              isOk
                  ? stage.detailTime
                  : isNow
                      ? 'ahora'
                      : '—',
              style: cd
                  .style(
                    11.5,
                    isNow ? FontWeight.w600 : FontWeight.w400,
                    isNow ? cd.acc : cd.ink2,
                  )
                  .copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderLine(
    BuildContext context, {
    required CatalogRepository catalog,
    required CalculateBurgerPriceUseCase priceCalc,
    required dynamic line,
  }) {
    final cd = context.cd;
    final product = catalog.getProductById(line.productId);
    final size = catalog.getSizeById(line.sizeId);
    final extrasText = line.extraIds.isNotEmpty
        ? ' · ${(line.extraIds as List<String>).map((e) => catalog.getExtraById(e).name).join(', ')}'
        : '';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cd.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: cd.soft,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(3),
            child: CdBurgerArt(
              product: product,
              extraIds: line.extraIds,
              patties: size.patties,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: cd.style(14.5, FontWeight.w600),
                ),
                const SizedBox(height: 1),
                Text(
                  '${size.name}$extrasText · ${line.quantity} u.',
                  style: cd.style(11.5, FontWeight.w400, cd.ink2),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          CdPrice(
            amount: priceCalc.lineTotal(line),
            fontSize: 15,
            currencySize: 11.5,
            currencyOffset: 1.5,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context, {
    required String label,
    required String value,
    bool isTotal = false,
  }) {
    final cd = context.cd;
    return Container(
      margin: isTotal ? const EdgeInsets.only(top: 6) : null,
      padding: const EdgeInsets.symmetric(vertical: 11),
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
              cd.ink,
              isTotal ? -0.38 : 0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFactRow(
    BuildContext context, {
    required String icon,
    required String label,
    required String value,
    bool isLast = false,
  }) {
    final cd = context.cd;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: isLast
          ? null
          : BoxDecoration(
              border: Border(bottom: BorderSide(color: cd.line)),
            ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: cd.soft,
              borderRadius: BorderRadius.circular(13),
            ),
            alignment: Alignment.center,
            child: CdIcon(icon, size: 19, color: cd.acc),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: cd.style(11, FontWeight.w400, cd.ink2),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  style: cd.style(13.5, FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
