import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../app/di.dart';
import '../../../app/theme.dart';
import '../../../core/toaster.dart';
import '../../../domain/models/burger_product.dart';
import '../../../shared/icons/cd_icon.dart';
import '../../../shared/widgets/cd_bottom_tabs.dart';
import '../../../shared/widgets/cd_burger_art.dart';
import '../../../shared/widgets/cd_button.dart';
import '../../../shared/widgets/cd_pressable.dart';
import '../../../shared/widgets/cd_price.dart';
import '../../../shared/widgets/cd_qty_stepper.dart';
import '../../../shared/widgets/cd_sheet.dart';
import '../../../shared/widgets/fly_to_cart_overlay.dart';
import '../../auth/presentation/auth_bloc.dart';
import '../../cart/presentation/cart_bloc.dart';
import '../../detail/presentation/burger_detail_cubit.dart';
import '../../profile/presentation/user_prefs_cubit.dart';
import 'catalog_bloc.dart';

/// Pantalla `#s-home`: barra superior, saludo, buscador, arco circular con categorías y grilla de hamburguesas.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    final catalogBloc = context.read<CatalogBloc>();
    _searchCtrl = TextEditingController(text: catalogBloc.state.searchQuery);
    catalogBloc.add(const CatalogStarted());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;

    return Scaffold(
      backgroundColor: cd.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
           SafeArea(
            bottom: false,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildTopBar(context),
                      _buildGreeting(context),
                      _buildSearchBar(context),
                    ],
                  ),
                ),
                SliverToBoxAdapter(
                  child: _buildArchAndGrid(context),
                ),
              ],
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 26,
            child: CdBottomTabs(currentTabId: 'home'),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final cd = context.cd;
    final flyCtrl = getIt<FlyToCartController>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
      child: Row(
        children: [
          // .av (iniciales MD)
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, auth) {
              return CdPressable(
                onTap: () => context.go('/profile'),
                scale: 0.92,
                semanticLabel: 'Perfil de ${auth.user.name}',
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: cd.acc,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    auth.user.initials,
                    style: cd.style(14, FontWeight.w700, Colors.white),
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 12),
          // .loc
          Expanded(
            child: BlocBuilder<UserPrefsCubit, UserPrefsState>(
              builder: (context, prefs) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showAddressSheet(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Entregar en',
                        style: cd.style(11, FontWeight.w500, cd.ink2),
                      ),
                      const SizedBox(height: 1),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              prefs.selectedAddress.line,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: cd.style(14, FontWeight.w600, cd.ink),
                            ),
                          ),
                          const SizedBox(width: 5),
                          CdIcon(
                            'i-down',
                            size: 16,
                            stroke: 2.2,
                            color: cd.ink,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          // #hm-bell
          CdRoundButton(
            icon: 'i-bell',
            ring: true,
            semanticLabel: 'Notificaciones',
            onTap: () => context
                .read<ToastCubit>()
                .show('Martes de brasa: 2x1 en la Clásica.'),
          ),
          const SizedBox(width: 12),
          // #hm-cart
          BlocBuilder<CartBloc, CartState>(
            builder: (context, cart) {
              return ListenableBuilder(
                listenable: flyCtrl,
                builder: (context, _) {
                  return TweenAnimationBuilder<double>(
                    key: ValueKey<int>(flyCtrl.cartBounceTick),
                    tween: Tween<double>(begin: 0.85, end: 1.0),
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.elasticOut,
                    builder: (context, scale, child) => Transform.scale(
                      scale: flyCtrl.cartBounceTick == 0 ? 1.0 : scale,
                      child: child,
                    ),
                    child: CdRoundButton(
                      key: flyCtrl.cartButtonKey,
                      icon: 'i-bag',
                      ring: true,
                      badgeCount: cart.totalCount,
                      semanticLabel: 'Mi carrito',
                      onTap: () => context.push('/cart'),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGreeting(BuildContext context) {
    final cd = context.cd;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
      child: RichText(
        text: TextSpan(
          style: cd.style(28, FontWeight.w700, cd.ink, -0.98, 1.2),
          children: [
            const TextSpan(text: '¿Hambre? '),
            TextSpan(
              text: 'Pide y come.',
              style: cd.style(
                28,
                FontWeight.w700,
                const Color(0xFF4E4845),
                -0.98,
                1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final cd = context.cd;
    return Container(
      margin: const EdgeInsets.fromLTRB(22, 15, 22, 0),
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: cd.soft,
        borderRadius: BorderRadius.circular(27),
        border: cd.cardRing,
      ),
      child: Row(
        children: [
          const CdIcon(
            'i-search',
            size: 19,
            color: Color(0xFFB6B6BC),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              onChanged: (val) =>
                  context.read<CatalogBloc>().add(CatalogSearchChanged(val)),
              style: cd.style(14.5, FontWeight.w400, cd.ink),
              decoration: InputDecoration(
                hintText: 'Busca tu hamburguesa',
                hintStyle: cd.style(
                  14.5,
                  FontWeight.w400,
                  const Color(0xFFB6B6BC),
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (_searchCtrl.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                _searchCtrl.clear();
                context
                    .read<CatalogBloc>()
                    .add(const CatalogSearchChanged(''));
                setState(() {});
              },
              child: CdIcon('i-close', size: 17, color: cd.ink2),
            ),
        ],
      ),
    );
  }

  Widget _buildArchAndGrid(BuildContext context) {
    final cd = context.cd;

    return BlocBuilder<CatalogBloc, CatalogState>(
      builder: (context, catalog) {
        return Padding(
          padding: const EdgeInsets.only(top: 29),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Fondo del arco circular (77px de curva arriba + cuerpo #141112 abajo)
              Positioned.fill(
                child: CustomPaint(
                  painter: _CircularArchPainter(
                    color: cd.arch,
                    archHeight: 77,
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 30),
                  // Categorías montadas sobre la curva del arco (.cats)
                  _buildCurvedCategories(context, catalog),
                  // Grilla de productos (.grid)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 66, 18, 130),
                    child: catalog.isSkeletonLoading
                        ? _buildSkeletonGrid(context)
                        : catalog.filteredProducts.isEmpty
                            ? _buildEmptySearch(context)
                            : _buildProductGrid(
                                context,
                                catalog.filteredProducts,
                              ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCurvedCategories(BuildContext context, CatalogState catalog) {
    final cd = context.cd;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final cat in catalog.categories)
            Expanded(
              child: Transform.translate(
                offset: Offset(0, cat.arcOffset),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context
                      .read<CatalogBloc>()
                      .add(CatalogCategorySelected(cat.id)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedScale(
                        scale:
                            catalog.selectedCategoryId == cat.id ? 1.04 : 1.0,
                        duration: const Duration(milliseconds: 220),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: catalog.selectedCategoryId == cat.id
                                ? cd.acc
                                : cd.card,
                            shape: BoxShape.circle,
                            border: catalog.selectedCategoryId == cat.id
                                ? null
                                : cd.softRing,
                            boxShadow: catalog.selectedCategoryId == cat.id
                                ? [
                                    BoxShadow(
                                      color: cd.acc.withValues(alpha: 0.8),
                                      blurRadius: 22,
                                      offset: const Offset(0, 10),
                                      spreadRadius: -10,
                                    ),
                                  ]
                                : null,
                          ),
                          alignment: Alignment.center,
                          child: CdIcon(
                            cat.icon,
                            size: 26,
                            color: catalog.selectedCategoryId == cat.id
                                ? Colors.white
                                : cd.ink,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        cat.name,
                        style: cd.style(
                          11.5,
                          catalog.selectedCategoryId == cat.id
                              ? FontWeight.w600
                              : FontWeight.w500,
                          catalog.selectedCategoryId == cat.id
                              ? cd.ink
                              : cd.ink2,
                        ),
                      ),
                      const SizedBox(height: 5),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: catalog.selectedCategoryId == cat.id ? 17 : 0,
                        height: 2.5,
                        decoration: BoxDecoration(
                          color: cd.acc,
                          borderRadius: BorderRadius.circular(2),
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

  Widget _buildProductGrid(
    BuildContext context,
    List<BurgerProduct> products,
  ) {
    final rows = <Widget>[];
    for (var i = 0; i < products.length; i += 2) {
      if (i > 0) {
        rows.add(const SizedBox(height: 58));
      }
      final left = products[i];
      final right = i + 1 < products.length ? products[i + 1] : null;
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _ProductGridCard(
                key: ValueKey<String>('card-${left.id}'),
                product: left,
                index: i,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: right != null
                  ? _ProductGridCard(
                      key: ValueKey<String>('card-${right.id}'),
                      product: right,
                      index: i + 1,
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _buildSkeletonGrid(BuildContext context) {
    return Column(
      children: [
        Row(
          children: const [
            Expanded(child: _SkeletonProductCard()),
            SizedBox(width: 13),
            Expanded(child: _SkeletonProductCard()),
          ],
        ),
        const SizedBox(height: 58),
        Row(
          children: const [
            Expanded(child: _SkeletonProductCard()),
            SizedBox(width: 13),
            Expanded(child: _SkeletonProductCard()),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptySearch(BuildContext context) {
    final cd = context.cd;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
      child: Column(
        children: [
          Opacity(
            opacity: 0.55,
            child: CdIcon(
              'i-search',
              size: 84,
              color: cd.ink2,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Nada con ese nombre',
            style: cd.style(17, FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Prueba con «doble», «pollo» o «rocoto».',
            textAlign: TextAlign.center,
            style: cd.style(13, FontWeight.w400, cd.ink2),
          ),
        ],
      ),
    );
  }
}

class _ProductGridCard extends StatefulWidget {
  const _ProductGridCard({
    super.key,
    required this.product,
    required this.index,
  });

  final BurgerProduct product;
  final int index;

  @override
  State<_ProductGridCard> createState() => _ProductGridCardState();
}

class _ProductGridCardState extends State<_ProductGridCard>
    with SingleTickerProviderStateMixin {
  final GlobalKey _thumbKey = GlobalKey();
  late final AnimationController _thumbBounce;

  @override
  void initState() {
    super.initState();
    _thumbBounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _thumbBounce.dispose();
    super.dispose();
  }

  void _openDetail() {
    context.read<BurgerDetailCubit>().openProduct(widget.product.id);
    context.push('/det/${widget.product.id}');
  }

  void _quickAdd() {
    _thumbBounce.forward(from: 0);
    context.read<CartBloc>().add(CartQuickAddSimple(widget.product.id));
    getIt<FlyToCartController>().fly(
      sourceKey: _thumbKey,
      product: widget.product,
      onComplete: () {
        if (mounted) {
          context
              .read<ToastCubit>()
              .show('${widget.product.name} va al carrito.');
        }
      },
    );
  }

  void _quickDecrement() {
    context.read<CartBloc>().add(CartQuickDecrementSimple(widget.product.id));
  }

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    final m = widget.product;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 420 + widget.index * 45),
      curve: const Cubic(0.22, 1, 0.3, 1),
      builder: (context, t, child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - t)),
            child: child,
          ),
        );
      },
      child: CdPressable(
        onTap: _openDetail,
        scale: 0.978,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            // Cuerpo de la tarjeta (.pc)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 76, 14, 16),
              decoration: BoxDecoration(
                color: cd.card,
                borderRadius: BorderRadius.circular(24),
                border: cd.cardRing,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // .off
                  if (m.discountPercent > 0)
                    Container(
                      height: 25,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      margin: const EdgeInsets.only(bottom: 9),
                      decoration: BoxDecoration(
                        color: cd.acc,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '-${m.discountPercent}%',
                            style: cd.style(11.5, FontWeight.w600, Colors.white),
                          ),
                        ],
                      ),
                    )
                  else
                    const SizedBox(height: 34),
                  // h4
                  Text(
                    m.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: cd.style(14.5, FontWeight.w600, cd.ink, -0.29),
                  ),
                  const SizedBox(height: 3),
                  // small
                  Text(
                    m.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: cd.style(11.5, FontWeight.w400, cd.ink2),
                  ),
                  const SizedBox(height: 13),
                  // .row
                  BlocBuilder<CartBloc, CartState>(
                    builder: (context, _) {
                      final qty = context.read<CartBloc>().simpleQtyOf(m.id);
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CdPrice(amount: m.price),
                          CdCardStepper(
                            quantity: qty,
                            productName: m.name,
                            onIncrement: _quickAdd,
                            onDecrement: _quickDecrement,
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            // .thumb (top: -56px, 136x136)
            Positioned(
              top: -56,
              child: AnimatedBuilder(
                animation: _thumbBounce,
                builder: (context, child) {
                  final v = _thumbBounce.value;
                  double scale = 1.0;
                  double dy = 0.0;
                  if (v > 0 && v < 1) {
                    if (v < 0.4) {
                      final u = v / 0.4;
                      scale = 1.0 - 0.16 * u;
                      dy = 8.0 * u;
                    } else {
                      final u = (v - 0.4) / 0.6;
                      scale = 0.84 + 0.16 * Curves.elasticOut.transform(u);
                      dy = 8.0 * (1 - u);
                    }
                  }
                  return Transform.translate(
                    offset: Offset(0, dy),
                    child: Transform.scale(
                      scale: scale,
                      child: child,
                    ),
                  );
                },
                child: SizedBox(
                  key: _thumbKey,
                  width: 136,
                  height: 136,
                  child: Hero(
                    tag: 'burger-hero-${m.id}',
                    child: CdBurgerArt(
                      product: m,
                      patties: m.basePatties,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonProductCard extends StatefulWidget {
  const _SkeletonProductCard();

  @override
  State<_SkeletonProductCard> createState() => _SkeletonProductCardState();
}

class _SkeletonProductCardState extends State<_SkeletonProductCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmer;

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1250),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    return AnimatedBuilder(
      animation: _shimmer,
      builder: (context, _) {
        final baseColor = const Color(0xFF2D2829);
        final hiColor = const Color(0xFF3D3638);
        final t = (0.5 - (_shimmer.value - 0.5).abs()) * 2;
        final c = Color.lerp(baseColor, hiColor, t)!;

        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(14, 76, 14, 16),
              decoration: BoxDecoration(
                color: cd.card,
                borderRadius: BorderRadius.circular(24),
                border: cd.cardRing,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 25,
                    margin: const EdgeInsets.only(bottom: 9),
                    decoration: BoxDecoration(
                      color: c,
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  Container(
                    width: 110,
                    height: 13,
                    decoration: BoxDecoration(
                      color: c,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 82,
                    height: 10,
                    decoration: BoxDecoration(
                      color: c,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  const SizedBox(height: 13),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 58,
                        height: 20,
                        decoration: BoxDecoration(
                          color: c,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              top: -56,
              child: Container(
                width: 118,
                height: 118,
                decoration: BoxDecoration(
                  color: c,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Dibuja el arco de círculo (`M0 77 A353 353 0 0 1 440 77 Z`) y el cuerpo `#141112`.
class _CircularArchPainter extends CustomPainter {
  const _CircularArchPainter({
    required this.color,
    required this.archHeight,
  });

  final Color color;
  final double archHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, archHeight)
      ..quadraticBezierTo(size.width / 2, -archHeight * 0.95, size.width, archHeight)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CircularArchPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.archHeight != archHeight;
}
