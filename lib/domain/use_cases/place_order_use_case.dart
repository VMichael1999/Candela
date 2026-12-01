import '../../core/formatters.dart';
import '../models/cart_line.dart';
import '../models/order.dart';
import 'calculate_burger_price_use_case.dart';

class PlaceOrderUseCase {
  const PlaceOrderUseCase(this._priceCalculator);

  final CalculateBurgerPriceUseCase _priceCalculator;

  Order call({
    required int nextSequence,
    required List<CartLine> cartLines,
    String? couponCode,
    DateTime? now,
  }) {
    final total = _priceCalculator.checkoutTotal(
      lines: cartLines,
      couponCode: couponCode,
    );
    return Order(
      code: 'CD-$nextSequence',
      lines: List<CartLine>.unmodifiable(cartLines),
      total: total,
      status: OrderStatus.live,
      whenText: 'hace un momento',
      eta: CdFormatters.etaText(now),
    );
  }
}
