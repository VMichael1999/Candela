import '../models/burger_product.dart';
import '../models/coupon.dart';

abstract class CatalogRepository {
  List<BurgerCategory> getCategories();
  List<BurgerProduct> getMenu();
  BurgerProduct getProductById(String id);
  List<BurgerSize> getSizes();
  BurgerSize getSizeById(String id);
  List<BurgerExtra> getExtras();
  BurgerExtra getExtraById(String id);
  List<Coupon> getCoupons();
  Coupon? getCouponByCode(String code);
  double get extraPattyPrice;
  double get deliveryFee;
}
