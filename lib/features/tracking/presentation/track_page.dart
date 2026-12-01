import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../app/di.dart';
import '../../../app/theme.dart';
import '../../../core/formatters.dart';
import '../../../core/toaster.dart';
import '../../../domain/models/cart_line.dart';
import '../../../domain/models/order.dart';
import '../../../domain/repositories/catalog_repository.dart';
import '../../../shared/icons/cd_icon.dart';
import '../../../shared/widgets/cd_burger_art.dart';
import '../../../shared/widgets/cd_button.dart';
import '../../../shared/widgets/cd_price.dart';
import '../../../shared/widgets/cd_sheet.dart';
import '../../orders/presentation/orders_bloc.dart';
import '../../profile/presentation/user_prefs_cubit.dart';
import 'live_order_bloc.dart';
import 'widgets/grill_stage_view.dart';

/// Pantalla `#s-track`: seguimiento en vivo de la parrilla, empaque en caja, reparto en moto y entrega.
class TrackPage extends StatefulWidget {
  const TrackPage({super.key});

  @override
  State<TrackPage> createState() => _TrackPageState();
}

class _TrackPageState extends State<TrackPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseDot;

  @override
  void initState() {
    super.initState();
    _pulseDot = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat(reverse: true);

    final liveBloc = context.read<LiveOrderBloc>();
    if (liveBloc.state.activeOrder == null) {
      final ordersBloc = context.read<OrdersBloc>();
      final seq = ordersBloc.state.sequence + 1;
      final demoLive = Order(
        code: 'CD-$seq',
        lines: const [
          CartLine(
            productId: 'doble',
            sizeId: 'd',
            extraIds: ['tocino'],
            quantity: 1,
          ),
        ],
        total: 48.8,
        status: OrderStatus.live,
        whenText: 'hace un momento',
        eta: CdFormatters.etaText(),
      );
      ordersBloc.add(OrderCreated(demoLive));
      liveBloc.add(LiveOrderStarted(demoLive));
    }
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

    return Scaffold(
      backgroundColor: cd.bg,
      body: BlocBuilder<LiveOrderBloc, LiveOrderState>(
        builder: (context, state) {
          final order = state.activeOrder ??
              Order(
                code: 'CD-1042',
                lines: const [
                  CartLine(
                    productId: 'doble',
                    sizeId: 'd',
                    extraIds: ['tocino'],
                    quantity: 1,
                  ),
                ],
                total: 48.8,
                status: OrderStatus.live,
                whenText: 'hace un momento',
                eta: '8:40 p. m.',
              );
          final firstLine = order.lines.isNotEmpty
              ? order.lines.first
              : const CartLine(
                  productId: 'doble',
                  sizeId: 'd',
                  extraIds: ['tocino'],
                );
          final product = catalog.getProductById(firstLine.productId);
          final size = catalog.getSizeById(firstLine.sizeId);
          final stage = state.currentStage;
          final st = state.step;

          final noteText = st == 4
              ? 'Gracias por pedir en Candela. Cuéntanos qué te pareció.'
              : st == 3
                  ? 'Ten listo el código del pedido para recibirlo.'
                  : 'Te avisamos apenas salga de la parrilla.';

          return Stack(
            fit: StackFit.expand,
            children: [
              SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 110),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // .tk-rail
                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
                        child: Row(
                          children: [
                            Container(
                              height: 30,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 11),
                              decoration: BoxDecoration(
                                color: cd.soft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CdIcon('i-ticket', size: 14, color: cd.ink2),
                                  const SizedBox(width: 7),
                                  Text(
                                    'Pedido ${order.code}',
                                    style: cd.style(11.5, FontWeight.w600),
                                  ),
                                  Text(
                                    ' · ${order.lines.length} ítem',
                                    style: cd.style(
                                      11.5,
                                      FontWeight.w500,
                                      cd.ink2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => context
                                  .read<LiveOrderBloc>()
                                  .add(const LiveOrderSkipped()),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 6,
                                ),
                                child: Text(
                                  'Saltar ⏩',
                                  style: cd.style(12, FontWeight.w500, cd.ink2),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // .tk-head
                      Padding(
                        padding: const EdgeInsets.fromLTRB(34, 18, 34, 0),
                        child: Column(
                          children: [
                            Text(
                              stage.title,
                              textAlign: TextAlign.center,
                              style: cd.style(
                                23,
                                FontWeight.w700,
                                cd.ink,
                                -0.69,
                                1.2,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              stage.subtitle,
                              textAlign: TextAlign.center,
                              style: cd.style(13, FontWeight.w400, cd.ink2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // .tk-stage
                      GrillStageView(
                        stage: stage,
                        product: product,
                        dialText: state.dialText,
                      ),
                      const SizedBox(height: 14),
                      // .tk-steps
                      _buildStepsBar(context, state),
                      // .tk-info
                      _buildOrderInfoCard(
                        context,
                        catalog: catalog,
                        order: order,
                        line: firstLine,
                        product: product,
                        size: size,
                        state: state,
                      ),
                      // .tk-note
                      Padding(
                        padding: const EdgeInsets.fromLTRB(40, 14, 40, 0),
                        child: Text(
                          noteText,
                          textAlign: TextAlign.center,
                          style: cd.style(11.5, FontWeight.w400, cd.ink3),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // .tk-cta
              Positioned(
                left: 22,
                right: 22,
                bottom: 26,
                child: st == 4
                    ? Row(
                        children: [
                          Expanded(
                            flex: 10,
                            child: CdButton(
                              label: 'Calificar',
                              icon: 'i-star',
                              soft: true,
                              onTap: () => showRatingSheet(
                                context,
                                order,
                                onRated: (ratedOrder) {
                                  if (context.mounted) {
                                    context.read<OrdersBloc>().add(
                                          OrderSelectedForDetail(order.code),
                                        );
                                    context.go('/order/${order.code}');
                                  }
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 12,
                            child: CdButton(
                              label: 'Ver detalle',
                              icon: 'i-ticket',
                              onTap: () {
                                context.read<OrdersBloc>().add(
                                      OrderSelectedForDetail(order.code),
                                    );
                                context.go('/order/${order.code}');
                              },
                            ),
                          ),
                        ],
                      )
                    : CdButton(
                        label: st >= 2
                            ? 'Ver mi pedido'
                            : 'Ver detalle del pedido',
                        soft: st < 2,
                        onTap: () {
                          context
                              .read<OrdersBloc>()
                              .add(OrderSelectedForDetail(order.code));
                          context.push('/order/${order.code}');
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStepsBar(BuildContext context, LiveOrderState state) {
    final cd = context.cd;
    final stages = state.stages;
    final cur = state.step;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < stages.length; i++)
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 21,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Líneas conectoras izquierda y derecha
                        Row(
                          children: [
                            Expanded(
                              child: i == 0
                                  ? const SizedBox.shrink()
                                  : Container(
                                      height: 2,
                                      color: i <= cur ? cd.acc : cd.line,
                                    ),
                            ),
                            Expanded(
                              child: i == stages.length - 1
                                  ? const SizedBox.shrink()
                                  : Container(
                                      height: 2,
                                      color: i < cur ? cd.acc : cd.line,
                                    ),
                            ),
                          ],
                        ),
                        // .dot
                        _buildStepDot(context, index: i, currentStep: cur),
                      ],
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    stages[i].shortName,
                    textAlign: TextAlign.center,
                    style: cd.style(
                      10.5,
                      i == cur ? FontWeight.w600 : FontWeight.w500,
                      i == cur ? cd.ink : cd.ink2,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStepDot(
    BuildContext context, {
    required int index,
    required int currentStep,
  }) {
    final cd = context.cd;
    final isDone = index < currentStep;
    final isCurrent = index == currentStep;
    final isReadyFill = isCurrent && index == 3;

    if (isDone || isReadyFill) {
      return Container(
        width: 21,
        height: 21,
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
      );
    }

    if (isCurrent) {
      return Container(
        width: 21,
        height: 21,
        decoration: BoxDecoration(
          color: cd.bg,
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
              child: Opacity(
                opacity: 0.75 + 0.25 * t,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: cd.acc,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    return Container(
      width: 21,
      height: 21,
      decoration: BoxDecoration(
        color: cd.bg,
        shape: BoxShape.circle,
        border: Border.all(color: cd.line, width: 2),
      ),
    );
  }

  Widget _buildOrderInfoCard(
    BuildContext context, {
    required CatalogRepository catalog,
    required Order order,
    required CartLine line,
    required dynamic product,
    required dynamic size,
    required LiveOrderState state,
  }) {
    final cd = context.cd;
    final st = state.step;
    final extrasText = line.extraIds.isNotEmpty
        ? ' · ${line.extraIds.map((id) => catalog.getExtraById(id).name).join(', ')}'
        : '';
    final rider = state.rider;

    return Container(
      margin: const EdgeInsets.fromLTRB(22, 20, 22, 0),
      decoration: BoxDecoration(
        color: cd.card,
        borderRadius: BorderRadius.circular(22),
        border: cd.softRing,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // .tk-line
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: cd.soft,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  padding: const EdgeInsets.all(2),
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: cd.style(14.5, FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${size.name}$extrasText',
                        style: cd.style(11.5, FontWeight.w400, cd.ink2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                CdPrice(amount: order.total),
              ],
            ),
          ),
          // .tk-rider
          if (st == 3 || st == 4)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: cd.line)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: cd.accSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      rider.initials,
                      style: cd.style(13, FontWeight.w700, cd.acc),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rider.name,
                          style: cd.style(13.5, FontWeight.w600),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          rider.vehicle,
                          style: cd.style(11, FontWeight.w400, cd.ink2),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CdIcon('i-star', size: 13, color: cd.acc),
                      const SizedBox(width: 3),
                      Text(
                        '${rider.rating}',
                        style: cd.style(12, FontWeight.w600, cd.ink2),
                      ),
                    ],
                  ),
                  const SizedBox(width: 11),
                  CdRoundButton(
                    icon: 'i-bell',
                    size: 36,
                    iconSize: 17,
                    onTap: () => context.read<ToastCubit>().show(
                          'Abriríamos el chat con ${rider.firstName}.',
                        ),
                  ),
                ],
              ),
            ),
          // .tk-meta
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: cd.line)),
            ),
            child: BlocBuilder<UserPrefsCubit, UserPrefsState>(
              builder: (context, prefs) {
                return IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          child: Row(
                            children: [
                              CdIcon('i-clock', size: 17, color: cd.acc),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      st == 4
                                          ? 'Entregado'
                                          : st >= 2
                                              ? 'Llega'
                                              : 'Lista',
                                      style: cd.style(
                                        10.5,
                                        FontWeight.w400,
                                        cd.ink2,
                                      ),
                                    ),
                                    Text(
                                      order.eta,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: cd.style(12.5, FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(width: 1, color: cd.line),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          child: Row(
                            children: [
                              CdIcon('i-pin', size: 17, color: cd.acc),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Entregar en',
                                      style: cd.style(
                                        10.5,
                                        FontWeight.w400,
                                        cd.ink2,
                                      ),
                                    ),
                                    Text(
                                      prefs.selectedAddress.line,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: cd.style(12.5, FontWeight.w600),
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
