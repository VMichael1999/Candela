import 'package:equatable/equatable.dart';

class CartLine extends Equatable {
  const CartLine({
    required this.productId,
    required this.sizeId,
    this.extraIds = const [],
    this.quantity = 1,
  });

  final String productId;
  final String sizeId;
  final List<String> extraIds;
  final int quantity;

  String get signature => '$productId|$sizeId|${extraIds.join(',')}';

  bool isSimpleFor(String defaultSizeId) =>
      sizeId == defaultSizeId && extraIds.isEmpty;

  CartLine copyWith({
    String? productId,
    String? sizeId,
    List<String>? extraIds,
    int? quantity,
  }) {
    return CartLine(
      productId: productId ?? this.productId,
      sizeId: sizeId ?? this.sizeId,
      extraIds: extraIds ?? this.extraIds,
      quantity: quantity ?? this.quantity,
    );
  }

  factory CartLine.fromJson(Map<String, dynamic> json) {
    return CartLine(
      productId: json['id'] as String? ?? json['productId'] as String,
      sizeId: json['sz'] as String? ?? json['sizeId'] as String? ?? 's',
      extraIds: ((json['ex'] ?? json['extraIds']) as List? ?? const [])
          .map((e) => e.toString())
          .toList(),
      quantity: ((json['q'] ?? json['quantity']) as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': productId,
        'sz': sizeId,
        'ex': extraIds,
        'q': quantity,
      };

  @override
  List<Object?> get props => [productId, sizeId, extraIds, quantity];
}
