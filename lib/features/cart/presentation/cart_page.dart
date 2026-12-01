import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../app/di.dart';
import '../../../app/theme.dart';
import '../../../core/formatters.dart';
import '../../../domain/repositories/catalog_repository.dart';
import '../../../shared/icons/cd_icon.dart';
import '../../../shared/widgets/cd_burger_art.dart';
import '../../../shared/widgets/cd_button.dart';
import '../../../shared/widgets/cd_nav_bar.dart';
import '../../../shared/widgets/cd_price.dart';
import '../../../shared/widgets/cd_qty_stepper.dart';
import 'cart_bloc.dart';

/// Pantalla `#s-cart`: lista de ítems en el carrito, resumen y estado vacío.
class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    final catalog = getIt<CatalogRepository>();

    return Scaffold(
      backgroundColor: cd.bg,
      body: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          final cartBloc = context.read<CartBloc>();
          if (state.isEmpty) {
            return SafeArea(
              child: Column(
                children: [
                  const CdNavBar(title: 'Mi carrito'),
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 30),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Opacity(
                              opacity: 0.9,
                              child: CdIcon(
                                'a-empty',
                                width: 150,
                                height: 150,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Tu carrito está vacío',
                              style: cd.style(19, FontWeight.w700),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Elige una hamburguesa y la mandamos a la parrilla.',
                              textAlign: TextAlign.center,
                              style: cd.style(13.5, FontWeight.w400, cd.ink2),
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: 220,
                              child: CdButton(
                                label: 'Ver la carta',
                                onTap: () => context.go('/home'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final sub = cartBloc.subtotal;
          final deliv = cartBloc.deliveryFee;
          final tot = cartBloc.total;

          return Stack(
            fit: StackFit.expand,
            children: [
              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    const CdNavBar(title: 'Mi carrito'),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(22, 0, 22, 130),
                        child: Column(
                          children: [
                            for (var i = 0; i < state.lines.length; i++)
                              _buildCartItem(
                                context,
                                catalog: catalog,
                                cartBloc: cartBloc,
                                index: i,
                              ),
                            const SizedBox(height: 18),
                            _buildSummaryRow(
                              context,
                              label: 'Subtotal',
                              value: 'S/ ${CdFormatters.sol(sub)}',
                            ),
                            _buildSummaryRow(
                              context,
                              label: 'Delivery',
                              value: 'S/ ${CdFormatters.sol(deliv)}',
                            ),
                            _buildSummaryRow(
                              context,
                              label: 'Total',
                              value: 'S/ ${CdFormatters.sol(tot)}',
                              isTotal: true,
                            ),
                          ],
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
                  label: 'Ir a pagar · S/ ${CdFormatters.sol(tot)}',
                  onTap: () => context.push('/checkout'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCartItem(
    BuildContext context, {
    required CatalogRepository catalog,
    required CartBloc cartBloc,
    required int index,
  }) {
    final cd = context.cd;
    final line = cartBloc.state.lines[index];
    final product = catalog.getProductById(line.productId);
    final size = catalog.getSizeById(line.sizeId);
    final extrasNames = line.extraIds
        .map((id) => catalog.getExtraById(id).name)
        .join(', ');
    final subLabel =
        '${size.name}${extrasNames.isNotEmpty ? ' · $extrasNames' : ''}';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: cd.style(14.5, FontWeight.w600),
                ),
                const SizedBox(height: 1),
                Text(
                  subLabel,
                  style: cd.style(11.5, FontWeight.w400, cd.ink2),
                ),
                const SizedBox(height: 5),
                CdPrice(
                  amount: cartBloc.lineTotal(line),
                  fontSize: 15,
                  currencySize: 11.5,
                  currencyOffset: 1.5,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          CdQtySelector(
            quantity: line.quantity,
            compact: true,
            onDecrement: () => cartBloc.add(
              CartLineQuantityChanged(index: index, delta: -1),
            ),
            onIncrement: () => cartBloc.add(
              CartLineQuantityChanged(index: index, delta: 1),
            ),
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
              cd.ink,
              isTotal ? -0.38 : 0,
            ),
          ),
        ],
      ),
    );
  }
}
