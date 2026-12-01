import 'package:equatable/equatable.dart';
import '../../core/formatters.dart';
import 'cart_line.dart';

enum OrderStatus { live, done }

enum GrillSceneType { grillPhoto, grillMeatPhoto, boxClosing, mapRoute, boxDelivered }

class OrderStageInfo extends Equatable {
  const OrderStageInfo({
    required this.index,
    required this.shortName,
    required this.title,
    required this.subtitle,
    required this.detailSubtitle,
    required this.detailTime,
    required this.dialY,
    required this.fireY,
    required this.smokeY,
    required this.sceneType,
    this.imageAsset,
  });

  final int index;
  final String shortName;
  final String title;
  final String subtitle;
  final String detailSubtitle;
  final String detailTime;
  final double dialY;
  final double fireY;
  final double smokeY;
  final GrillSceneType sceneType;
  final String? imageAsset;

  @override
  List<Object?> get props => [
        index,
        shortName,
        title,
        subtitle,
        detailSubtitle,
        detailTime,
        dialY,
        fireY,
        smokeY,
        sceneType,
        imageAsset,
      ];
}

class RiderInfo extends Equatable {
  const RiderInfo({
    required this.name,
    required this.vehicle,
    required this.rating,
  });

  final String name;
  final String vehicle;
  final double rating;

  String get initials => CdFormatters.initials(name);
  String get firstName => name.split(' ').first;

  factory RiderInfo.fromJson(Map<String, dynamic> json) {
    return RiderInfo(
      name: json['name'] as String,
      vehicle: json['vehicle'] as String,
      rating: (json['rating'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'vehicle': vehicle,
        'rating': rating,
      };

  @override
  List<Object?> get props => [name, vehicle, rating];
}

class Order extends Equatable {
  const Order({
    required this.code,
    required this.lines,
    required this.total,
    required this.status,
    required this.whenText,
    required this.eta,
    this.rating,
    this.ratingTags = const [],
  });

  final String code;
  final List<CartLine> lines;
  final double total;
  final OrderStatus status;
  final String whenText;
  final String eta;
  final int? rating;
  final List<String> ratingTags;

  bool get isDone => status == OrderStatus.done;
  bool get isLive => status == OrderStatus.live;

  String get capitalizedWhen => whenText.isEmpty
      ? ''
      : '${whenText[0].toUpperCase()}${whenText.substring(1)}';

  Order copyWith({
    String? code,
    List<CartLine>? lines,
    double? total,
    OrderStatus? status,
    String? whenText,
    String? eta,
    int? rating,
    List<String>? ratingTags,
  }) {
    return Order(
      code: code ?? this.code,
      lines: lines ?? this.lines,
      total: total ?? this.total,
      status: status ?? this.status,
      whenText: whenText ?? this.whenText,
      eta: eta ?? this.eta,
      rating: rating ?? this.rating,
      ratingTags: ratingTags ?? this.ratingTags,
    );
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      code: json['code'] as String,
      lines: ((json['lines'] as List?) ?? const [])
          .map((e) => CartLine.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
      total: (json['total'] as num).toDouble(),
      status: (json['st'] ?? json['status']) == 'live'
          ? OrderStatus.live
          : OrderStatus.done,
      whenText: json['when'] as String? ??
          json['whenText'] as String? ??
          'hace un momento',
      eta: json['eta'] as String? ?? '8:40 p. m.',
      rating: ((json['rate'] ?? json['rating']) as num?)?.toInt(),
      ratingTags: ((json['ratingTags'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'lines': lines.map((l) => l.toJson()).toList(),
        'total': total,
        'st': status == OrderStatus.live ? 'live' : 'done',
        'when': whenText,
        'eta': eta,
        'rate': rating,
        'ratingTags': ratingTags,
      };

  @override
  List<Object?> get props => [
        code,
        lines,
        total,
        status,
        whenText,
        eta,
        rating,
        ratingTags,
      ];
}
