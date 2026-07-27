import 'package:flutter/material.dart';

class FoodApiEndpoints {
  FoodApiEndpoints._();

  static const String baseUrl    = 'https://free-food-menus-api-two.vercel.app';
  static const String all        = '$baseUrl/all';
  static const String pagination = '$baseUrl/pagination?page=';

  static const String bbqs         = '$baseUrl/bbqs';
  static const String breads       = '$baseUrl/breads';
  static const String burgers      = '$baseUrl/burgers';
  static const String desserts     = '$baseUrl/desserts';
  static const String drinks       = '$baseUrl/drinks';
  static const String friedChicken = '$baseUrl/fried-chicken';
  static const String pizzas       = '$baseUrl/pizzas';
  static const String pork         = '$baseUrl/pork';
  static const String sandwiches   = '$baseUrl/sandwiches';
  static const String sausages     = '$baseUrl/sausages';
  static const String steaks       = '$baseUrl/steaks';

  static const Map<String, String> categories = {
    'BBQs': bbqs,
    'Breads': breads,
    'Burgers': burgers,
    'Desserts': desserts,
    'Drinks': drinks,
    'Fried Chicken': friedChicken,
    'Pizzas': pizzas,
    'Pork': pork,
    'Sandwiches': sandwiches,
    'Sausages': sausages,
    'Steaks': steaks,
  };

  static const Map<String, IconData> categoryIcons = {
    'BBQs': Icons.outdoor_grill,
    'Breads': Icons.bakery_dining,
    'Burgers': Icons.lunch_dining,
    'Desserts': Icons.cake,
    'Drinks': Icons.local_drink,
    'Fried Chicken': Icons.set_meal,
    'Pizzas': Icons.local_pizza,
    'Pork': Icons.restaurant,
    'Sandwiches': Icons.fastfood,
    'Sausages': Icons.dinner_dining,
    'Steaks': Icons.food_bank,
  };

  static const Map<String, Color> categoryColors = {
    'BBQs': Color(0xFFFFEBEE),
    'Breads': Color(0xFFFFF8E1),
    'Burgers': Color(0xFFFFF3E0),
    'Desserts': Color(0xFFFCE4EC),
    'Drinks': Color(0xFFE3F2FD),
    'Fried Chicken': Color(0xFFFFF9C4),
    'Pizzas': Color(0xFFFFEBEE),
    'Pork': Color(0xFFF3E5F5),
    'Sandwiches': Color(0xFFE8F5E9),
    'Sausages': Color(0xFFFBE9E7),
    'Steaks': Color(0xFFEDE7F6),
  };

  static const Map<String, Color> categoryIconColors = {
    'BBQs': Color(0xFFD32F2F),
    'Breads': Color(0xFFF57C00),
    'Burgers': Color(0xFFE65100),
    'Desserts': Color(0xFFAD1457),
    'Drinks': Color(0xFF1565C0),
    'Fried Chicken': Color(0xFFF9A825),
    'Pizzas': Color(0xFFBF360C),
    'Pork': Color(0xFF6A1B9A),
    'Sandwiches': Color(0xFF2E7D32),
    'Sausages': Color(0xFFBF360C),
    'Steaks': Color(0xFF4527A0),
  };
}
