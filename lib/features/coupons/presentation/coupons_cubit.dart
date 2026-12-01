import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/models/coupon.dart';
import '../../../domain/repositories/catalog_repository.dart';

class CouponsCubit extends Cubit<List<Coupon>> {
  CouponsCubit(CatalogRepository catalogRepository)
      : super(catalogRepository.getCoupons());

  int get applicableCount => state.where((c) => c.applicable).length;
}
