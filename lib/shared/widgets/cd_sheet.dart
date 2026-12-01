import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../app/di.dart';
import '../../app/theme.dart';
import '../../core/toaster.dart';
import '../../domain/models/order.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../domain/repositories/order_repository.dart';
import '../../features/checkout/presentation/checkout_cubit.dart';
import '../../features/coupons/presentation/coupons_cubit.dart';
import '../../features/orders/presentation/orders_bloc.dart';
import '../../features/profile/presentation/user_prefs_cubit.dart';
import '../icons/cd_icon.dart';
import 'cd_pressable.dart';

/// Muestra una hoja inferior con el estilo `.sheet` de Candela.
Future<T?> showCdSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  final cd = context.cd;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x6B0A0806),
    builder: (sheetCtx) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetCtx).bottom,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: cd.card,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 34),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                builder(sheetCtx),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Hoja `#sh-addr`: selector de dirección de entrega (`openAddr()`).
Future<void> showAddressSheet(BuildContext context) {
  return showCdSheet<void>(
    context,
    builder: (ctx) {
      final cd = ctx.cd;
      return BlocBuilder<UserPrefsCubit, UserPrefsState>(
        builder: (context, prefs) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Entregar en',
                style: cd.style(19, FontWeight.w700),
              ),
              const SizedBox(height: 14),
              for (final addr in prefs.addresses)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: CdPressable(
                    onTap: () {
                      context.read<UserPrefsCubit>().selectAddress(addr.title);
                      Navigator.of(ctx).pop();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cd.card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: cd.line),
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
                            child: CdIcon('i-pin', size: 20, color: cd.ink),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  addr.title,
                                  style: cd.style(14, FontWeight.w600),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  addr.line,
                                  style: cd.style(11.5, FontWeight.w400, cd.ink2),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: prefs.selectedAddress.title == addr.title
                                  ? cd.ink
                                  : Colors.transparent,
                              border: Border.all(
                                color: prefs.selectedAddress.title == addr.title
                                    ? cd.ink
                                    : cd.line,
                                width: 1.6,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: prefs.selectedAddress.title == addr.title
                                ? CdIcon(
                                    'i-check',
                                    size: 13,
                                    stroke: 3,
                                    color: cd.bg,
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      );
    },
  );
}

/// Hoja `#sh-cup`: selector de cupones (`openCup()`).
Future<void> showCouponSheet(BuildContext context) {
  return showCdSheet<void>(
    context,
    builder: (ctx) {
      final cd = ctx.cd;
      final coupons = ctx.read<CouponsCubit>().state;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tus cupones',
            style: cd.style(19, FontWeight.w700),
          ),
          const SizedBox(height: 14),
          for (final c in coupons)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Opacity(
                opacity: c.applicable ? 1.0 : 0.45,
                child: CdPressable(
                  onTap: c.applicable
                      ? () {
                          context.read<CheckoutCubit>().applyCoupon(c.code);
                          Navigator.of(ctx).pop();
                          context.read<ToastCubit>().show('Cupón aplicado.');
                        }
                      : null,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cd.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: cd.line),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 38,
                          decoration: BoxDecoration(
                            color: cd.accSoft,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            c.badge,
                            style: cd.style(13, FontWeight.w700, cd.acc),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.code,
                                style: cd.style(14, FontWeight.w600),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                c.description,
                                style: cd.style(11.5, FontWeight.w400, cd.ink2),
                              ),
                            ],
                          ),
                        ),
                        if (c.applicable)
                          CdIcon('i-chev', size: 19, color: cd.ink3)
                        else
                          Text(
                            'No aplica',
                            style: cd.style(11.5, FontWeight.w400, cd.ink3),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// Hoja `#sh-rate`: calificar el pedido (`openRate(code)`).
Future<void> showRatingSheet(
  BuildContext context,
  Order order, {
  void Function(Order order)? onRated,
}) {
  return showCdSheet<void>(
    context,
    builder: (ctx) => _RatingSheetContent(
      order: order,
      onRated: onRated,
    ),
  );
}

class _RatingSheetContent extends StatefulWidget {
  const _RatingSheetContent({
    required this.order,
    this.onRated,
  });
  final Order order;
  final void Function(Order order)? onRated;

  @override
  State<_RatingSheetContent> createState() => _RatingSheetContentState();
}

class _RatingSheetContentState extends State<_RatingSheetContent> {
  late int _stars;
  final List<String> _selectedTags = [];

  @override
  void initState() {
    super.initState();
    _stars = widget.order.rating ?? 0;
  }

  void _toggleTag(String tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    final catalog = getIt<CatalogRepository>();
    final orderRepo = getIt<OrderRepository>();
    final firstProduct = catalog.getProductById(
      widget.order.lines.isNotEmpty
          ? widget.order.lines.first.productId
          : 'pollo',
    );
    final labels = orderRepo.getRatingLabels();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '¿Cómo estuvo tu pedido?',
          style: cd.style(22, FontWeight.w700, Colors.white, -0.4),
        ),
        const SizedBox(height: 5),
        Text(
          '${firstProduct.name} · Pedido ${widget.order.code}',
          style: cd.style(13.5, FontWeight.w400, const Color(0xFF9E9B9B)),
        ),
        const SizedBox(height: 24),
        // 5 estrellas
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 1; i <= 5; i++) ...[
              if (i > 1) const SizedBox(width: 14),
              CdPressable(
                onTap: () => setState(() => _stars = i),
                scale: 0.9,
                semanticLabel: '$i estrellas',
                child: AnimatedScale(
                  scale: i <= _stars ? 1.08 : 1.0,
                  duration: const Duration(milliseconds: 160),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(
                      child: CdIcon(
                        'i-star',
                        size: 34,
                        color: i <= _stars
                            ? cd.acc
                            : const Color(0xFF4A4445),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            _stars == 0
                ? 'Toca una estrella'
                : labels[_stars.clamp(0, labels.length - 1)],
            style: cd.style(13.5, FontWeight.w400, const Color(0xFF9E9B9B)),
          ),
        ),
        const SizedBox(height: 20),
        // Chips en 2 filas centradas idénticas a la maqueta (protegidas contra desbordamiento)
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _RateTagChip(
                    label: 'Llegó caliente',
                    selected: _selectedTags.contains('Llegó caliente'),
                    onTap: () => _toggleTag('Llegó caliente'),
                  ),
                  const SizedBox(width: 8),
                  _RateTagChip(
                    label: 'Bien armada',
                    selected: _selectedTags.contains('Bien armada'),
                    onTap: () => _toggleTag('Bien armada'),
                  ),
                  const SizedBox(width: 8),
                  _RateTagChip(
                    label: 'Buen empaque',
                    selected: _selectedTags.contains('Buen empaque'),
                    onTap: () => _toggleTag('Buen empaque'),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _RateTagChip(
                    label: 'Rápido',
                    selected: _selectedTags.contains('Rápido'),
                    onTap: () => _toggleTag('Rápido'),
                  ),
                  const SizedBox(width: 8),
                  _RateTagChip(
                    label: 'Punto de cocción',
                    selected: _selectedTags.contains('Punto de cocción'),
                    onTap: () => _toggleTag('Punto de cocción'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        CdPressable(
          onTap: _stars > 0
              ? () {
                  final ratedOrder = widget.order.copyWith(
                    rating: _stars,
                    ratingTags: List<String>.from(_selectedTags),
                    status: OrderStatus.done,
                  );
                  context.read<OrdersBloc>().add(
                        OrderRated(
                          code: widget.order.code,
                          stars: _stars,
                          tags: List<String>.from(_selectedTags),
                        ),
                      );
                  Navigator.of(context).pop();
                  context.read<ToastCubit>().show(
                        _stars >= 4
                            ? '¡Gracias! Se lo contamos a la parrilla.'
                            : 'Gracias, lo tomamos en cuenta.',
                      );
                  widget.onRated?.call(ratedOrder);
                }
              : null,
          scale: 0.98,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 58,
            width: double.infinity,
            decoration: BoxDecoration(
              color: _stars > 0
                  ? cd.acc
                  : const Color(0xFF7E3526),
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: Text(
              'Enviar calificación',
              style: cd.style(
                15.5,
                FontWeight.w600,
                _stars > 0
                    ? Colors.white
                    : const Color(0xFF9E5C4E),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RateTagChip extends StatelessWidget {
  const _RateTagChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    return CdPressable(
      onTap: onTap,
      scale: 0.96,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 13),
        decoration: BoxDecoration(
          color: selected
              ? cd.accSoft
              : const Color(0xFF262223),
          borderRadius: BorderRadius.circular(19),
          border: Border.all(
            color: selected
                ? cd.acc
                : Colors.white.withValues(alpha: 0.05),
            width: 1,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: cd.style(
            12.5,
            FontWeight.w600,
            selected ? cd.acc : Colors.white,
          ),
        ),
      ),
    );
  }
}
