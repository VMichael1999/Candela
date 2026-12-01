import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import '../../../domain/models/delivery_address.dart';
import '../../../domain/models/payment_method.dart';
import '../../../domain/repositories/user_repository.dart';

class UserPrefsState extends Equatable {
  const UserPrefsState({
    required this.selectedAddressTitle,
    required this.selectedPaymentId,
    required this.addresses,
    required this.paymentMethods,
  });

  final String selectedAddressTitle;
  final String selectedPaymentId;
  final List<DeliveryAddress> addresses;
  final List<PaymentMethod> paymentMethods;

  DeliveryAddress get selectedAddress => addresses.firstWhere(
        (a) => a.title == selectedAddressTitle,
        orElse: () => addresses.first,
      );

  PaymentMethod get selectedPayment => paymentMethods.firstWhere(
        (p) => p.id == selectedPaymentId,
        orElse: () => paymentMethods.first,
      );

  UserPrefsState copyWith({
    String? selectedAddressTitle,
    String? selectedPaymentId,
    List<DeliveryAddress>? addresses,
    List<PaymentMethod>? paymentMethods,
  }) {
    return UserPrefsState(
      selectedAddressTitle: selectedAddressTitle ?? this.selectedAddressTitle,
      selectedPaymentId: selectedPaymentId ?? this.selectedPaymentId,
      addresses: addresses ?? this.addresses,
      paymentMethods: paymentMethods ?? this.paymentMethods,
    );
  }

  @override
  List<Object?> get props => [
        selectedAddressTitle,
        selectedPaymentId,
        addresses,
        paymentMethods,
      ];
}

class UserPrefsCubit extends HydratedCubit<UserPrefsState> {
  UserPrefsCubit(UserRepository userRepository)
      : _userRepository = userRepository,
        super(
          UserPrefsState(
            selectedAddressTitle:
                userRepository.getSavedAddresses().first.title,
            selectedPaymentId: userRepository.getPaymentMethods().first.id,
            addresses: userRepository.getSavedAddresses(),
            paymentMethods: userRepository.getPaymentMethods(),
          ),
        );

  final UserRepository _userRepository;

  void selectAddress(String title) {
    emit(state.copyWith(selectedAddressTitle: title));
  }

  void selectPayment(String id) {
    emit(state.copyWith(selectedPaymentId: id));
  }

  @override
  UserPrefsState? fromJson(Map<String, dynamic> json) {
    return UserPrefsState(
      selectedAddressTitle: json['selectedAddressTitle'] as String? ?? 'Casa',
      selectedPaymentId: json['selectedPaymentId'] as String? ?? 'visa',
      addresses: _userRepository.getSavedAddresses(),
      paymentMethods: _userRepository.getPaymentMethods(),
    );
  }

  @override
  Map<String, dynamic>? toJson(UserPrefsState state) => {
        'selectedAddressTitle': state.selectedAddressTitle,
        'selectedPaymentId': state.selectedPaymentId,
      };
}
