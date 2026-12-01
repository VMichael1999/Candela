import '../../domain/models/burger_product.dart';
import '../../domain/models/coupon.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/candela_seed_data.dart';

class InMemoryCatalogRepository implements CatalogRepository {
  const InMemoryCatalogRepository();

  @override
  List<BurgerCategory> getCategories() => CandelaSeedData.categories;

  @override
  List<BurgerProduct> getMenu() => CandelaSeedData.menu;

  @override
  BurgerProduct getProductById(String id) {
    return CandelaSeedData.menu.firstWhere(
      (m) => m.id == id,
      orElse: () => CandelaSeedData.menu.first,
    );
  }

  @override
  List<BurgerSize> getSizes() => CandelaSeedData.sizes;

  @override
  BurgerSize getSizeById(String id) {
    return CandelaSeedData.sizes.firstWhere(
      (s) => s.id == id,
      orElse: () => CandelaSeedData.sizes.first,
    );
  }

  @override
  List<BurgerExtra> getExtras() => CandelaSeedData.extras;

  @override
  BurgerExtra getExtraById(String id) {
    return CandelaSeedData.extras.firstWhere(
      (e) => e.id == id,
      orElse: () => CandelaSeedData.extras.first,
    );
  }

  @override
  List<Coupon> getCoupons() => CandelaSeedData.coupons;

  @override
  Coupon? getCouponByCode(String code) {
    for (final c in CandelaSeedData.coupons) {
      if (c.code == code) return c;
    }
    return null;
  }

  @override
  double get extraPattyPrice => CandelaSeedData.extraPattyPrice;

  @override
  double get deliveryFee => CandelaSeedData.deliveryFee;
}
