import '../models/burger_product.dart';
import '../models/cart_line.dart';
import '../repositories/catalog_repository.dart';

class CalculateBurgerPriceUseCase {
  const CalculateBurgerPriceUseCase(this._catalog);

  final CatalogRepository _catalog;

  double unitPrice({
    required BurgerProduct product,
    required BurgerSize size,
    required List<String> extraIds,
  }) {
    final extrasTotal = extraIds.fold<double>(
      0,
      (sum, id) => sum + _catalog.getExtraById(id).price,
    );
    final extraPatties = (size.patties - product.basePatties) * _catalog.extraPattyPrice;
    return product.price + extraPatties + extrasTotal;
  }

  double lineTotal(CartLine line) {
    final product = _catalog.getProductById(line.productId);
    final size = _catalog.getSizeById(line.sizeId);
    return unitPrice(
          product: product,
          size: size,
          extraIds: line.extraIds,
        ) *
        line.quantity;
  }

  double cartSubtotal(List<CartLine> lines) {
    return lines.fold<double>(0, (sum, line) => sum + lineTotal(line));
  }

  double checkoutTotal({
    required List<CartLine> lines,
    String? couponCode,
  }) {
    if (lines.isEmpty) return 0;
    final sub = cartSubtotal(lines);
    final hasCoupon = couponCode != null && couponCode.isNotEmpty;
    return sub * (hasCoupon ? 0.9 : 1.0) + _catalog.deliveryFee;
  }

  int calculateCalories({
    required BurgerProduct product,
    required BurgerSize size,
    required List<String> extraIds,
  }) {
    final extraPattiesCal = (size.patties - product.basePatties) * 230;
    final extrasCal = extraIds.fold<int>(
      0,
      (sum, id) => sum + _catalog.getExtraById(id).calories,
    );
    return product.calories + extraPattiesCal + extrasCal;
  }

  int calculateGrams({
    required BurgerProduct product,
    required BurgerSize size,
  }) {
    return product.gramsPerPatty * size.patties;
  }
}
