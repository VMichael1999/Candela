import 'package:equatable/equatable.dart';

class Coupon extends Equatable {
  const Coupon({
    required this.badge,
    required this.code,
    required this.description,
    required this.applicable,
  });

  final String badge;
  final String code;
  final String description;
  final bool applicable;

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      badge: json['badge'] as String,
      code: json['code'] as String,
      description: json['description'] as String,
      applicable: json['applicable'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'badge': badge,
        'code': code,
        'description': description,
        'applicable': applicable,
      };

  @override
  List<Object?> get props => [badge, code, description, applicable];
}
