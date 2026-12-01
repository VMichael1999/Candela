import '../../domain/models/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/candela_seed_data.dart';

class InMemoryOrderRepository implements OrderRepository {
  const InMemoryOrderRepository();

  @override
  Order getDemoOrder() => CandelaSeedData.demoOrder;

  @override
  List<OrderStageInfo> getOrderStages() => CandelaSeedData.orderStages;

  @override
  RiderInfo getRiderInfo() => CandelaSeedData.rider;

  @override
  List<String> getRatingTags() => CandelaSeedData.ratingTags;

  @override
  List<String> getRatingLabels() => CandelaSeedData.ratingLabels;
}
