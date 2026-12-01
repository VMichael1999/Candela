import '../../domain/models/delivery_address.dart';
import '../../domain/models/payment_method.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/candela_seed_data.dart';

class InMemoryUserRepository implements UserRepository {
  const InMemoryUserRepository();

  @override
  UserProfile getDefaultUser() => CandelaSeedData.defaultUser;

  @override
  List<DeliveryAddress> getSavedAddresses() => CandelaSeedData.addresses;

  @override
  List<PaymentMethod> getPaymentMethods() => CandelaSeedData.paymentMethods;

  @override
  List<String> getDefaultFavorites() => CandelaSeedData.defaultFavorites;
}
