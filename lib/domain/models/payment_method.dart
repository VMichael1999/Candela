import 'package:equatable/equatable.dart';

class PaymentMethod extends Equatable {
  const PaymentMethod({
    required this.id,
    required this.name,
    required this.maskedNumber,
    this.artSymbol,
    this.iconName,
  });

  final String id;
  final String name;
  final String maskedNumber;
  final String? artSymbol;
  final String? iconName;

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: json['id'] as String,
      name: json['name'] as String,
      maskedNumber: json['maskedNumber'] as String,
      artSymbol: json['artSymbol'] as String?,
      iconName: json['iconName'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'maskedNumber': maskedNumber,
        'artSymbol': artSymbol,
        'iconName': iconName,
      };

  @override
  List<Object?> get props => [id, name, maskedNumber, artSymbol, iconName];
}
