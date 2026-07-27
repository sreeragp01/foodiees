import 'package:equatable/equatable.dart';

class FoodItem extends Equatable {
  final String id;
  final String name;
  final String description;
  final double price;
  final String image;
  final String category;
  final double rating;
  final int reviews;
  final bool isPopular;
  final bool isVeg;
  final int prepTimeMinutes;
  final List<String> ingredients;

  const FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.category,
    this.rating = 4.0,
    this.reviews = 0,
    this.isPopular = false,
    this.isVeg = false,
    this.prepTimeMinutes = 20,
    this.ingredients = const [],
  });

  factory FoodItem.fromJson(Map<String, dynamic> json, {String category = ''}) {
    return FoodItem(
      id: json['id']?.toString() ??
          json['_id']?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      name: json['name']?.toString() ?? json['title']?.toString() ?? 'Unknown',
      description: json['dsc']?.toString() ??
          json['description']?.toString() ??
          'Delicious food prepared with fresh ingredients.',
      price: _parsePrice(json['price']),
      image: json['img']?.toString() ??
          json['image']?.toString() ??
          json['thumbnail']?.toString() ??
          '',
      category: json['category']?.toString() ?? category,
      rating: _parseDouble(json['rating']) ?? 4.0 + (json['id'].hashCode % 10) * 0.1,
      reviews: (json['reviews'] as int?) ?? (50 + (json['id']?.hashCode ?? 0) % 200),
      isPopular: json['isPopular'] as bool? ?? false,
      isVeg: json['isVeg'] as bool? ?? false,
      prepTimeMinutes: (json['prepTime'] as int?) ?? (10 + (json['id']?.hashCode ?? 0) % 30),
      ingredients: json['ingredients'] != null
          ? List<String>.from(json['ingredients'] as List)
          : [],
    );
  }

  static double _parsePrice(dynamic val) {
    if (val == null) return 199;
    if (val is double) return val;
    if (val is int) return val.toDouble();
    final str = val.toString().replaceAll(RegExp(r'[^\d.]'), '');
    return double.tryParse(str) ?? 199;
  }

  static double? _parseDouble(dynamic val) {
    if (val == null) return null;
    if (val is double) return val;
    if (val is int) return val.toDouble();
    return double.tryParse(val.toString());
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'description': description,
    'price': price, 'image': image, 'category': category,
    'rating': rating, 'reviews': reviews,
  };

  FoodItem copyWith({int? quantity}) => FoodItem(
    id: id, name: name, description: description,
    price: price, image: image, category: category,
    rating: rating, reviews: reviews, isPopular: isPopular,
    isVeg: isVeg, prepTimeMinutes: prepTimeMinutes, ingredients: ingredients,
  );

  @override
  List<Object?> get props => [id, category];
}
