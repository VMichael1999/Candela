import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/models/cart_line.dart';
import '../../../domain/use_cases/calculate_burger_price_use_case.dart';

class CheckoutState extends Equatable {
  const CheckoutState({
    this.couponCode,
  });

  final String? couponCode;

  bool get hasCoupon => couponCode != null && couponCode!.isNotEmpty;

  CheckoutState copyWith({
    String? Function()? couponCode,
  }) {
    return CheckoutState(
      couponCode: couponCode != null ? couponCode() : this.couponCode,
    );
  }

  @override
  List<Object?> get props => [couponCode];
}

class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit(this._priceCalculator) : super(const CheckoutState());

  final CalculateBurgerPriceUseCase _priceCalculator;

  void applyCoupon(String code) {
    emit(state.copyWith(couponCode: () => code));
  }

  void clearCoupon() {
    emit(state.copyWith(couponCode: () => null));
  }

  double discountFor(List<CartLine> lines) {
    if (!state.hasCoupon) return 0;
    return _priceCalculator.cartSubtotal(lines) * 0.1;
  }

  double totalFor(List<CartLine> lines) {
    return _priceCalculator.checkoutTotal(
      lines: lines,
      couponCode: state.couponCode,
    );
  }
}
