import '../models/delivery_address.dart';
import '../models/payment_method.dart';
import '../models/user_profile.dart';

abstract class UserRepository {
  UserProfile getDefaultUser();
  List<DeliveryAddress> getSavedAddresses();
  List<PaymentMethod> getPaymentMethods();
  List<String> getDefaultFavorites();
}
