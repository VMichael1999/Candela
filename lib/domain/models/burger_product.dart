import 'package:equatable/equatable.dart';

class BurgerCategory extends Equatable {
  const BurgerCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.arcOffset,
  });

  final String id;
  final String name;
  final String icon;
  final double arcOffset;

  factory BurgerCategory.fromJson(Map<String, dynamic> json) {
    return BurgerCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String,
      arcOffset: (json['arcOffset'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'arcOffset': arcOffset,
      };

  @override
  List<Object?> get props => [id, name, icon, arcOffset];
}

class BurgerAnatomy extends Equatable {
  const BurgerAnatomy({
    this.patties = 1,
    this.cheese = 0,
    this.lettuce = false,
    this.tomato = false,
    this.seeds = false,
    this.bacon = false,
    this.egg = false,
    this.onion = false,
    this.chicken = false,
    this.veggie = false,
  });

  final int patties;
  final int cheese;
  final bool lettuce;
  final bool tomato;
  final bool seeds;
  final bool bacon;
  final bool egg;
  final bool onion;
  final bool chicken;
  final bool veggie;

  BurgerAnatomy copyWith({
    int? patties,
    int? cheese,
    bool? lettuce,
    bool? tomato,
    bool? seeds,
    bool? bacon,
    bool? egg,
    bool? onion,
    bool? chicken,
    bool? veggie,
  }) {
    return BurgerAnatomy(
      patties: patties ?? this.patties,
      cheese: cheese ?? this.cheese,
      lettuce: lettuce ?? this.lettuce,
      tomato: tomato ?? this.tomato,
      seeds: seeds ?? this.seeds,
      bacon: bacon ?? this.bacon,
      egg: egg ?? this.egg,
      onion: onion ?? this.onion,
      chicken: chicken ?? this.chicken,
      veggie: veggie ?? this.veggie,
    );
  }

  factory BurgerAnatomy.fromJson(Map<String, dynamic> json) {
    return BurgerAnatomy(
      patties: (json['patties'] as num?)?.toInt() ?? 1,
      cheese: (json['cheese'] as num?)?.toInt() ?? 0,
      lettuce: json['lettuce'] as bool? ?? false,
      tomato: json['tomato'] as bool? ?? false,
      seeds: json['seeds'] as bool? ?? false,
      bacon: json['bacon'] as bool? ?? false,
      egg: json['egg'] as bool? ?? false,
      onion: json['onion'] as bool? ?? false,
      chicken: json['chicken'] as bool? ?? false,
      veggie: json['veggie'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'patties': patties,
        'cheese': cheese,
        'lettuce': lettuce,
        'tomato': tomato,
        'seeds': seeds,
        'bacon': bacon,
        'egg': egg,
        'onion': onion,
        'chicken': chicken,
        'veggie': veggie,
      };

  @override
  List<Object?> get props => [
        patties,
        cheese,
        lettuce,
        tomato,
        seeds,
        bacon,
        egg,
        onion,
        chicken,
        veggie,
      ];
}

class BurgerProduct extends Equatable {
  const BurgerProduct({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.categoryId,
    required this.price,
    required this.calories,
    required this.basePatties,
    required this.gramsPerPatty,
    required this.rating,
    required this.reviews,
    required this.discountPercent,
    required this.anatomy,
    required this.description,
  });

  final String id;
  final String name;
  final String subtitle;
  final String categoryId;
  final double price;
  final int calories;
  final int basePatties;
  final int gramsPerPatty;
  final double rating;
  final int reviews;
  final int discountPercent;
  final BurgerAnatomy anatomy;
  final String description;

  String get defaultSizeId => basePatties == 2
      ? 'd'
      : basePatties >= 3
          ? 't'
          : 's';

  String get photoAsset => 'assets/images/b-$id.webp';
  String get tallPhotoAsset => 'assets/images/t-$id.webp';

  factory BurgerProduct.fromJson(Map<String, dynamic> json) {
    return BurgerProduct(
      id: json['id'] as String,
      name: json['name'] as String,
      subtitle: json['subtitle'] as String,
      categoryId: json['categoryId'] as String,
      price: (json['price'] as num).toDouble(),
      calories: (json['calories'] as num).toInt(),
      basePatties: (json['basePatties'] as num).toInt(),
      gramsPerPatty: (json['gramsPerPatty'] as num).toInt(),
      rating: (json['rating'] as num).toDouble(),
      reviews: (json['reviews'] as num).toInt(),
      discountPercent: (json['discountPercent'] as num?)?.toInt() ?? 0,
      anatomy: BurgerAnatomy.fromJson(
        (json['anatomy'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'subtitle': subtitle,
        'categoryId': categoryId,
        'price': price,
        'calories': calories,
        'basePatties': basePatties,
        'gramsPerPatty': gramsPerPatty,
        'rating': rating,
        'reviews': reviews,
        'discountPercent': discountPercent,
        'anatomy': anatomy.toJson(),
        'description': description,
      };

  @override
  List<Object?> get props => [
        id,
        name,
        subtitle,
        categoryId,
        price,
        calories,
        basePatties,
        gramsPerPatty,
        rating,
        reviews,
        discountPercent,
        anatomy,
        description,
      ];
}

class BurgerSize extends Equatable {
  const BurgerSize({
    required this.id,
    required this.name,
    required this.patties,
    required this.heroScale,
  });

  final String id;
  final String name;
  final int patties;
  final double heroScale;

  factory BurgerSize.fromJson(Map<String, dynamic> json) {
    return BurgerSize(
      id: json['id'] as String,
      name: json['name'] as String,
      patties: (json['patties'] as num).toInt(),
      heroScale: (json['heroScale'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'patties': patties,
        'heroScale': heroScale,
      };

  @override
  List<Object?> get props => [id, name, patties, heroScale];
}

class BurgerExtra extends Equatable {
  const BurgerExtra({
    required this.id,
    required this.name,
    required this.icon,
    required this.price,
    required this.calories,
  });

  final String id;
  final String name;
  final String icon;
  final double price;
  final int calories;

  factory BurgerExtra.fromJson(Map<String, dynamic> json) {
    return BurgerExtra(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String,
      price: (json['price'] as num).toDouble(),
      calories: (json['calories'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'price': price,
        'calories': calories,
      };

  @override
  List<Object?> get props => [id, name, icon, price, calories];
}
