import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../app/di.dart';
import '../../../app/theme.dart';
import '../../../core/formatters.dart';
import '../../../domain/models/order.dart';
import '../../../domain/repositories/catalog_repository.dart';
import '../../../shared/icons/cd_icon.dart';
import '../../../shared/widgets/cd_bottom_tabs.dart';
import '../../../shared/widgets/cd_burger_art.dart';
import '../../../shared/widgets/cd_nav_bar.dart';
import '../../../shared/widgets/cd_pressable.dart';
import '../../../shared/widgets/cd_price.dart';
import '../../../shared/widgets/cd_sheet.dart';
import 'orders_bloc.dart';

/// Pantalla `#s-orders`: historial de pedidos y acceso a calificación o detalle.
class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    final catalog = getIt<CatalogRepository>();

    return Scaffold(
      backgroundColor: cd.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                const CdNavBar(title: 'Mis pedidos'),
                Expanded(
                  child: BlocBuilder<OrdersBloc, OrdersState>(
                    builder: (context, state) {
                      return ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(22, 8, 22, 130),
                        itemCount: state.orders.length,
                        itemBuilder: (context, index) {
                          final order = state.orders[index];
                          return _OrderCard(
                            order: order,
                            catalog: catalog,
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 26,
            child: CdBottomTabs(currentTabId: 'orders'),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.catalog,
  });

  final Order order;
  final CatalogRepository catalog;

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    final firstLine = order.lines.first;
    final product = catalog.getProductById(firstLine.productId);
    final size = catalog.getSizeById(firstLine.sizeId);
    final moreText =
        order.lines.length > 1 ? ' · +${order.lines.length - 1} más' : '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: CdPressable(
        onTap: () {
          context
              .read<OrdersBloc>()
              .add(OrderSelectedForDetail(order.code));
          context.push('/order/${order.code}');
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cd.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: cd.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // .hd
              Row(
                children: [
                  CdIcon('i-ticket', size: 20, color: cd.ink),
                  const SizedBox(width: 10),
                  Text(
                    'Pedido ${order.code}',
                    style: cd.style(13, FontWeight.w600),
                  ),
                  const Spacer(),
                  Container(
                    height: 25,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: order.isDone ? cd.okSoft : cd.accSoft,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CdIcon(
                          order.isDone ? 'i-check' : 'i-fire',
                          size: 12,
                          color: order.isDone ? cd.ok : cd.acc,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          order.isDone ? 'Entregado' : 'En la parrilla',
                          style: cd.style(
                            11,
                            FontWeight.w600,
                            order.isDone ? cd.ok : cd.acc,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // .ci
              Row(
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
                      extraIds: firstLine.extraIds,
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
                        const SizedBox(height: 1),
                        Text(
                          '${size.name}$moreText',
                          style: cd.style(11.5, FontWeight.w400, cd.ink2),
                        ),
                        const SizedBox(height: 5),
                        CdPrice(
                          amount: product.price,
                          fontSize: 15,
                          currencySize: 11.5,
                          currencyOffset: 1.5,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              // .ft
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: cd.line)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      order.capitalizedWhen,
                      style: cd.style(13, FontWeight.w400, cd.ink2),
                    ),
                    Text(
                      'S/ ${CdFormatters.sol(order.total)}',
                      style: cd.style(17, FontWeight.w700, cd.ink, -0.34),
                    ),
                  ],
                ),
              ),
              // Calificación si fue entregado
              if (order.isDone)
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.only(top: 12),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: cd.line)),
                  ),
                  child: order.rating != null
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (var i = 1; i <= 5; i++) ...[
                                  if (i > 1) const SizedBox(width: 2),
                                  CdIcon(
                                    'i-star',
                                    size: 14,
                                    color: i <= order.rating!
                                        ? cd.acc
                                        : cd.ink3,
                                  ),
                                ],
                              ],
                            ),
                            Text(
                              'Ya la calificaste',
                              style: cd.style(12, FontWeight.w400, cd.ink2),
                            ),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '¿Qué te pareció?',
                              style: cd.style(13, FontWeight.w400, cd.ink2),
                            ),
                            GestureDetector(
                              onTap: () => showRatingSheet(context, order),
                              child: Container(
                                height: 32,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 13),
                                decoration: BoxDecoration(
                                  color: cd.accSoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CdIcon('i-star', size: 14, color: cd.acc),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Calificar',
                                      style: cd.style(
                                        12.5,
                                        FontWeight.w600,
                                        cd.acc,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
