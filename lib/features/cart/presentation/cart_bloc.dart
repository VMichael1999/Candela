import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import '../../../domain/models/cart_line.dart';
import '../../../domain/repositories/catalog_repository.dart';
import '../../../domain/use_cases/calculate_burger_price_use_case.dart';

class CartState extends Equatable {
  const CartState({
    this.lines = const [],
  });

  final List<CartLine> lines;

  bool get isEmpty => lines.isEmpty;

  int get totalCount => lines.fold<int>(0, (sum, l) => sum + l.quantity);

  int simpleQtyOf(String productId, String defaultSizeId) {
    return lines
        .where((l) => l.productId == productId && l.isSimpleFor(defaultSizeId))
        .fold<int>(0, (sum, l) => sum + l.quantity);
  }

  CartState copyWith({
    List<CartLine>? lines,
  }) {
    return CartState(
      lines: lines ?? this.lines,
    );
  }

  @override
  List<Object?> get props => [lines];
}

sealed class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object?> get props => [];
}

class CartLineAdded extends CartEvent {
  const CartLineAdded(this.line);
  final CartLine line;

  @override
  List<Object?> get props => [line];
}

class CartQuickAddSimple extends CartEvent {
  const CartQuickAddSimple(this.productId);
  final String productId;

  @override
  List<Object?> get props => [productId];
}

class CartQuickDecrementSimple extends CartEvent {
  const CartQuickDecrementSimple(this.productId);
  final String productId;

  @override
  List<Object?> get props => [productId];
}

class CartLineQuantityChanged extends CartEvent {
  const CartLineQuantityChanged({
    required this.index,
    required this.delta,
  });

  final int index;
  final int delta;

  @override
  List<Object?> get props => [index, delta];
}

class CartOrderRepeated extends CartEvent {
  const CartOrderRepeated(this.lines);
  final List<CartLine> lines;

  @override
  List<Object?> get props => [lines];
}

class CartCleared extends CartEvent {
  const CartCleared();
}

class CartBloc extends HydratedBloc<CartEvent, CartState> {
  CartBloc({
    required CatalogRepository catalog,
    required CalculateBurgerPriceUseCase priceCalculator,
  })  : _catalog = catalog,
        _priceCalculator = priceCalculator,
        super(const CartState()) {
    on<CartLineAdded>((event, emit) {
      emit(_addLine(state, event.line));
    });

    on<CartQuickAddSimple>((event, emit) {
      final product = _catalog.getProductById(event.productId);
      final line = CartLine(
        productId: product.id,
        sizeId: product.defaultSizeId,
        extraIds: const [],
        quantity: 1,
      );
      emit(_addLine(state, line));
    });

    on<CartQuickDecrementSimple>((event, emit) {
      final product = _catalog.getProductById(event.productId);
      final idx = state.lines.indexWhere(
        (l) =>
            l.productId == product.id &&
            l.sizeId == product.defaultSizeId &&
            l.extraIds.isEmpty,
      );
      if (idx < 0) return;
      final next = List<CartLine>.from(state.lines);
      final current = next[idx];
      if (current.quantity <= 1) {
        next.removeAt(idx);
      } else {
        next[idx] = current.copyWith(quantity: current.quantity - 1);
      }
      emit(state.copyWith(lines: next));
    });

    on<CartLineQuantityChanged>((event, emit) {
      if (event.index < 0 || event.index >= state.lines.length) return;
      final next = List<CartLine>.from(state.lines);
      final current = next[event.index];
      final updatedQty = current.quantity + event.delta;
      if (updatedQty < 1) {
        next.removeAt(event.index);
      } else {
        next[event.index] = current.copyWith(quantity: updatedQty);
      }
      emit(state.copyWith(lines: next));
    });

    on<CartOrderRepeated>((event, emit) {
      var nextState = state;
      for (final line in event.lines) {
        nextState = _addLine(
          nextState,
          line.copyWith(extraIds: List<String>.from(line.extraIds)),
        );
      }
      emit(nextState);
    });

    on<CartCleared>((event, emit) {
      emit(const CartState(lines: []));
    });
  }

  final CatalogRepository _catalog;
  final CalculateBurgerPriceUseCase _priceCalculator;

  double get subtotal => _priceCalculator.cartSubtotal(state.lines);
  double get deliveryFee => _catalog.deliveryFee;
  double get total => state.isEmpty ? 0 : subtotal + deliveryFee;

  double lineTotal(CartLine line) => _priceCalculator.lineTotal(line);

  int simpleQtyOf(String productId) {
    final product = _catalog.getProductById(productId);
    return state.simpleQtyOf(productId, product.defaultSizeId);
  }

  static CartState _addLine(CartState current, CartLine incoming) {
    final next = List<CartLine>.from(current.lines);
    final idx = next.indexWhere((l) => l.signature == incoming.signature);
    if (idx >= 0) {
      next[idx] = next[idx].copyWith(
        quantity: next[idx].quantity + incoming.quantity,
      );
    } else {
      next.add(incoming);
    }
    return current.copyWith(lines: next);
  }

  @override
  CartState? fromJson(Map<String, dynamic> json) {
    final raw = json['lines'] as List?;
    if (raw == null) return const CartState();
    return CartState(
      lines: raw
          .map((e) => CartLine.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
    );
  }

  @override
  Map<String, dynamic>? toJson(CartState state) => {
        'lines': state.lines.map((l) => l.toJson()).toList(),
      };
}
