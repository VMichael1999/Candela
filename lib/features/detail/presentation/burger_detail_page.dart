import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../app/di.dart';
import '../../../app/theme.dart';
import '../../../core/formatters.dart';
import '../../../core/toaster.dart';
import '../../../domain/repositories/catalog_repository.dart';
import '../../../shared/icons/cd_icon.dart';
import '../../../shared/widgets/cd_burger_art.dart';
import '../../../shared/widgets/cd_button.dart';
import '../../../shared/widgets/cd_pressable.dart';
import '../../../shared/widgets/cd_price.dart';
import '../../../shared/widgets/cd_qty_stepper.dart';
import '../../cart/presentation/cart_bloc.dart';
import '../../favorites/presentation/favorites_cubit.dart';
import 'burger_detail_cubit.dart';

/// Pantalla `#s-det`: detalle de hamburguesa con tamaño, extras, calorías que ruedan y héroe que escala.
class BurgerDetailPage extends StatefulWidget {
  const BurgerDetailPage({
    super.key,
    required this.productId,
  });

  final String productId;

  @override
  State<BurgerDetailPage> createState() => _BurgerDetailPageState();
}

class _BurgerDetailPageState extends State<BurgerDetailPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dockPulse;

  @override
  void initState() {
    super.initState();
    _dockPulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    final cubit = context.read<BurgerDetailCubit>();
    if (cubit.state.product.id != widget.productId) {
      cubit.openProduct(widget.productId);
    }
  }

  @override
  void dispose() {
    _dockPulse.dispose();
    super.dispose();
  }

  void _addToCart(BurgerDetailState state) {
    _dockPulse.forward(from: 0);
    context.read<CartBloc>().add(CartLineAdded(state.toCartLine()));
    context.read<ToastCubit>().show('${state.product.name} va al carrito.');
    Future.delayed(const Duration(milliseconds: 360), () {
      if (mounted) {
        context.push('/cart');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    final catalog = getIt<CatalogRepository>();
    final sizes = catalog.getSizes();
    final extras = catalog.getExtras();

    return Scaffold(
      backgroundColor: cd.bg,
      body: BlocBuilder<BurgerDetailCubit, BurgerDetailState>(
        builder: (context, state) {
          final m = state.product;
          return Stack(
            fit: StackFit.expand,
            children: [
              SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 136),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // .dt-hero positioned top-right
                      Positioned(
                        top: 78,
                        right: -8,
                        width: 250,
                        height: 226,
                        child: IgnorePointer(
                          child: AnimatedScale(
                            scale: state.selectedSize.heroScale,
                            duration: const Duration(milliseconds: 450),
                            curve: const Cubic(0.3, 1.3, 0.5, 1.0),
                            alignment: const Alignment(0.0, 0.4),
                            child: Hero(
                              tag: 'burger-hero-${m.id}',
                              child: CdBurgerArt(
                                product: m,
                                extraIds: state.selectedExtraIds,
                                patties: state.selectedSize.patties,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // .dt-top
                          Padding(
                            padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                CdRoundButton(
                                  icon: 'i-back',
                                  semanticLabel: 'Volver',
                                  onTap: () {
                                    if (context.canPop()) {
                                      context.pop();
                                    } else {
                                      context.go('/home');
                                    }
                                  },
                                ),
                                BlocBuilder<FavoritesCubit, List<String>>(
                                  builder: (context, favs) {
                                    final isFav = favs.contains(m.id);
                                    return CdRoundButton(
                                      icon: 'i-heart',
                                      active: isFav,
                                      semanticLabel: 'Favorito',
                                      onTap: () {
                                        final added = context
                                            .read<FavoritesCubit>()
                                            .toggle(m.id);
                                        if (added) {
                                          context
                                              .read<ToastCubit>()
                                              .show('Guardada en favoritos.');
                                        }
                                      },
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          // .dt-head
                          Padding(
                            padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 230),
                                  child: Text(
                                    m.name,
                                    style: cd.style(
                                      27,
                                      FontWeight.w700,
                                      cd.ink,
                                      -0.81,
                                      1.14,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  m.subtitle,
                                  style: cd.style(13, FontWeight.w400, cd.ink2),
                                ),
                                const SizedBox(height: 9),
                                // .dt-stars
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (var i = 1; i <= 5; i++) ...[
                                      if (i > 1) const SizedBox(width: 3),
                                      CdIcon(
                                        'i-star',
                                        size: 14,
                                        color: i <= m.rating.round()
                                            ? cd.acc
                                            : cd.ink3,
                                      ),
                                    ],
                                    const SizedBox(width: 4),
                                    Text(
                                      '(${m.rating})',
                                      style: cd.style(
                                        12,
                                        FontWeight.w400,
                                        cd.ink2,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                // .dt-price
                                RollingText(
                                  valueKey: CdFormatters.sol(state.totalPrice),
                                  child: CdPrice(
                                    amount: state.totalPrice,
                                    fontSize: 32,
                                    currencySize: 14,
                                    currencyOffset: 4,
                                  ),
                                ),
                                if (state.quantity > 1) ...[
                                  const SizedBox(height: 5),
                                  Text(
                                    '${state.quantity} × S/ ${CdFormatters.sol(state.unitPrice)}',
                                    style: cd.style(
                                      12,
                                      FontWeight.w500,
                                      cd.ink2,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),
                                // .dt-facts
                                SizedBox(
                                  width: 155,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Calorías', style: cd.lbl),
                                      const SizedBox(height: 2),
                                      RollingText(
                                        valueKey: '${state.calories} cal',
                                        child: Text(
                                          '${state.calories} cal',
                                          style: cd.style(
                                            14.5,
                                            FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      Text('Tamaño / Porción', style: cd.lbl),
                                      const SizedBox(height: 2),
                                      RollingText(
                                        valueKey:
                                            '${state.selectedSize.name} / ${state.grams} g',
                                        child: Text(
                                          '${state.selectedSize.name} / ${state.grams} g',
                                          style: cd.style(
                                            14.5,
                                            FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // .dt-sec Tamaño
                          Padding(
                            padding: const EdgeInsets.fromLTRB(22, 26, 22, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Tamaño', style: cd.lbl),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    for (var i = 0; i < sizes.length; i++) ...[
                                      if (i > 0) const SizedBox(width: 10),
                                      Expanded(
                                        child: _DetailChip(
                                          label: sizes[i].name,
                                          selected: state.selectedSize.id ==
                                              sizes[i].id,
                                          isToggle: false,
                                          onTap: () => context
                                              .read<BurgerDetailCubit>()
                                              .selectSize(sizes[i].id),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // .dt-sec Extras
                          Padding(
                            padding: const EdgeInsets.fromLTRB(22, 26, 22, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Extras', style: cd.lbl),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    for (var i = 0; i < extras.length; i++) ...[
                                      if (i > 0) const SizedBox(width: 10),
                                      Expanded(
                                        child: _DetailChip(
                                          label: extras[i].name,
                                          icon: extras[i].icon,
                                          selected: state.selectedExtraIds
                                              .contains(extras[i].id),
                                          isToggle: true,
                                          onTap: () => context
                                              .read<BurgerDetailCubit>()
                                              .toggleExtra(extras[i].id),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // .dt-desc
                          Padding(
                            padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
                            child: Text(
                              m.description,
                              style: cd.style(
                                13.5,
                                FontWeight.w400,
                                cd.ink2,
                                0,
                                1.62,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // .dock
              Positioned(
                left: 22,
                right: 22,
                bottom: 26,
                child: AnimatedBuilder(
                  animation: _dockPulse,
                  builder: (context, child) {
                    final v = _dockPulse.value;
                    final scale = v < 0.5
                        ? 1.0 - 0.03 * (v / 0.5)
                        : 0.97 + 0.03 * ((v - 0.5) / 0.5);
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: Row(
                    children: [
                      CdQtySelector(
                        quantity: state.quantity,
                        onDecrement: () => context
                            .read<BurgerDetailCubit>()
                            .changeQuantity(-1),
                        onIncrement: () =>
                            context.read<BurgerDetailCubit>().changeQuantity(1),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CdButton(
                          label: 'Agregar al carrito',
                          icon: 'i-bag',
                          onTap: () => _addToCart(state),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({
    required this.label,
    required this.selected,
    required this.isToggle,
    required this.onTap,
    this.icon,
  });

  final String label;
  final String? icon;
  final bool selected;
  final bool isToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    final bg = selected
        ? (isToggle ? cd.accSoft : cd.acc)
        : cd.soft;
    final border = selected ? cd.acc : cd.line;
    final fg = selected
        ? (isToggle ? cd.acc : Colors.white)
        : cd.ink;

    return CdPressable(
      onTap: onTap,
      scale: 0.96,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 48,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              CdIcon(icon!, size: 17, color: fg),
              const SizedBox(width: 7),
            ],
            Text(
              label,
              style: cd.style(
                13.5,
                selected ? FontWeight.w600 : FontWeight.w500,
                fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
