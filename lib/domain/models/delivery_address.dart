import 'package:equatable/equatable.dart';

class DeliveryAddress extends Equatable {
  const DeliveryAddress({
    required this.title,
    required this.line,
    this.icon = 'i-pin',
  });

  final String title;
  final String line;
  final String icon;

  DeliveryAddress copyWith({
    String? title,
    String? line,
    String? icon,
  }) {
    return DeliveryAddress(
      title: title ?? this.title,
      line: line ?? this.line,
      icon: icon ?? this.icon,
    );
  }

  factory DeliveryAddress.fromJson(Map<String, dynamic> json) {
    return DeliveryAddress(
      title: json['title'] as String? ?? 'Casa',
      line: json['line'] as String? ?? 'Av. Grau 320, Barranco',
      icon: json['icon'] as String? ?? 'i-home',
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'line': line,
        'icon': icon,
      };

  @override
  List<Object?> get props => [title, line, icon];
}
