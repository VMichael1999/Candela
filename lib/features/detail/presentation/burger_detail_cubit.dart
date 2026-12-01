import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/models/burger_product.dart';
import '../../../domain/models/cart_line.dart';
import '../../../domain/repositories/catalog_repository.dart';
import '../../../domain/use_cases/calculate_burger_price_use_case.dart';

class BurgerDetailState extends Equatable {
  const BurgerDetailState({
    required this.product,
    required this.selectedSize,
    required this.selectedExtraIds,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.calories,
    required this.grams,
    this.pulseTick = 0,
    this.isGrowPulse = false,
  });

  final BurgerProduct product;
  final BurgerSize selectedSize;
  final List<String> selectedExtraIds;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final int calories;
  final int grams;
  final int pulseTick;
  final bool isGrowPulse;

  CartLine toCartLine() => CartLine(
        productId: product.id,
        sizeId: selectedSize.id,
        extraIds: List<String>.from(selectedExtraIds),
        quantity: quantity,
      );

  @override
  List<Object?> get props => [
        product,
        selectedSize,
        selectedExtraIds,
        quantity,
        unitPrice,
        totalPrice,
        calories,
        grams,
        pulseTick,
        isGrowPulse,
      ];
}

class BurgerDetailCubit extends Cubit<BurgerDetailState> {
  BurgerDetailCubit({
    required CatalogRepository catalog,
    required CalculateBurgerPriceUseCase priceCalculator,
    String initialProductId = 'clasica',
  })  : _catalog = catalog,
        _priceCalculator = priceCalculator,
        super(
          _buildState(
            catalog: catalog,
            priceCalculator: priceCalculator,
            product: catalog.getProductById(initialProductId),
            sizeId: catalog.getProductById(initialProductId).defaultSizeId,
            extraIds: const [],
            quantity: 1,
            pulseTick: 0,
            isGrowPulse: false,
          ),
        );

  final CatalogRepository _catalog;
  final CalculateBurgerPriceUseCase _priceCalculator;

  static BurgerDetailState _buildState({
    required CatalogRepository catalog,
    required CalculateBurgerPriceUseCase priceCalculator,
    required BurgerProduct product,
    required String sizeId,
    required List<String> extraIds,
    required int quantity,
    required int pulseTick,
    required bool isGrowPulse,
  }) {
    final size = catalog.getSizeById(sizeId);
    final unit = priceCalculator.unitPrice(
      product: product,
      size: size,
      extraIds: extraIds,
    );
    final cal = priceCalculator.calculateCalories(
      product: product,
      size: size,
      extraIds: extraIds,
    );
    final grams = priceCalculator.calculateGrams(
      product: product,
      size: size,
    );
    return BurgerDetailState(
      product: product,
      selectedSize: size,
      selectedExtraIds: List<String>.unmodifiable(extraIds),
      quantity: quantity,
      unitPrice: unit,
      totalPrice: unit * quantity,
      calories: cal,
      grams: grams,
      pulseTick: pulseTick,
      isGrowPulse: isGrowPulse,
    );
  }

  void openProduct(String productId) {
    final product = _catalog.getProductById(productId);
    emit(
      _buildState(
        catalog: _catalog,
        priceCalculator: _priceCalculator,
        product: product,
        sizeId: product.defaultSizeId,
        extraIds: const [],
        quantity: 1,
        pulseTick: 0,
        isGrowPulse: false,
      ),
    );
  }

  void selectSize(String sizeId) {
    if (state.selectedSize.id == sizeId) return;
    emit(
      _buildState(
        catalog: _catalog,
        priceCalculator: _priceCalculator,
        product: state.product,
        sizeId: sizeId,
        extraIds: state.selectedExtraIds,
        quantity: state.quantity,
        pulseTick: state.pulseTick + 1,
        isGrowPulse: true,
      ),
    );
  }

  void toggleExtra(String extraId) {
    final next = List<String>.from(state.selectedExtraIds);
    if (next.contains(extraId)) {
      next.remove(extraId);
    } else {
      next.add(extraId);
    }
    emit(
      _buildState(
        catalog: _catalog,
        priceCalculator: _priceCalculator,
        product: state.product,
        sizeId: state.selectedSize.id,
        extraIds: next,
        quantity: state.quantity,
        pulseTick: state.pulseTick + 1,
        isGrowPulse: false,
      ),
    );
  }

  void changeQuantity(int delta) {
    final nextQty = (state.quantity + delta).clamp(1, 9);
    if (nextQty == state.quantity) return;
    emit(
      _buildState(
        catalog: _catalog,
        priceCalculator: _priceCalculator,
        product: state.product,
        sizeId: state.selectedSize.id,
        extraIds: state.selectedExtraIds,
        quantity: nextQty,
        pulseTick: state.pulseTick + 1,
        isGrowPulse: false,
      ),
    );
  }
}
