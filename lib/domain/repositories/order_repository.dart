import '../models/order.dart';

abstract class OrderRepository {
  Order getDemoOrder();
  List<OrderStageInfo> getOrderStages();
  RiderInfo getRiderInfo();
  List<String> getRatingTags();
  List<String> getRatingLabels();
}
