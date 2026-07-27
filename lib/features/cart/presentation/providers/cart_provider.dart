import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:foodiees/features/food/data/models/food_item_model.dart';
import '../../../../core/constants/app_constants.dart';

class CartItem extends Equatable {
  final FoodItem food;
  final int quantity;
  final String? specialInstructions;

  const CartItem({required this.food, required this.quantity, this.specialInstructions});

  double get total => food.price * quantity;

  CartItem copyWith({int? quantity, String? specialInstructions}) => CartItem(
    food: food,
    quantity: quantity ?? this.quantity,
    specialInstructions: specialInstructions ?? this.specialInstructions,
  );

  Map<String, dynamic> toJson() => {
    'food': food.toJson(), 'quantity': quantity,
    'specialInstructions': specialInstructions,
  };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    food: FoodItem.fromJson(json['food'] as Map<String, dynamic>),
    quantity: json['quantity'] as int,
    specialInstructions: json['specialInstructions'] as String?,
  );

  @override
  List<Object?> get props => [food.id];
}

class CartState {
  final List<CartItem> items;
  final String? promoCode;
  final double promoDiscount;
  final String deliveryAddress;

  const CartState({
    this.items = const [],
    this.promoCode,
    this.promoDiscount = 0.0,
    this.deliveryAddress = '',
  });

  double get subtotal     => items.fold(0, (s, i) => s + i.total);
  double get deliveryFee  => subtotal == 0 ? 0 : (subtotal > 299 ? 0 : 29);
  double get platformFee  => subtotal == 0 ? 0 : 5;
  double get discountAmt  => subtotal * promoDiscount;
  double get total        => subtotal + deliveryFee + platformFee - discountAmt;
  int    get itemCount    => items.fold(0, (s, i) => s + i.quantity);
  bool   get isEmpty      => items.isEmpty;

  CartState copyWith({
    List<CartItem>? items, String? promoCode,
    double? promoDiscount, String? deliveryAddress,
  }) => CartState(
    items: items ?? this.items,
    promoCode: promoCode ?? this.promoCode,
    promoDiscount: promoDiscount ?? this.promoDiscount,
    deliveryAddress: deliveryAddress ?? this.deliveryAddress,
  );
}

class CartNotifier extends StateNotifier<CartState> {
  CartNotifier() : super(const CartState()) { _load(); }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json  = prefs.getString(AppConstants.cartKey);
      if (json != null) {
        final list  = jsonDecode(json) as List;
        final items = list.map((e) => CartItem.fromJson(e as Map<String, dynamic>)).toList();
        state = state.copyWith(items: items);
      }
    } catch (_) {}
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.cartKey,
        jsonEncode(state.items.map((e) => e.toJson()).toList()));
  }

  void addItem(FoodItem food, {int qty = 1}) {
    final idx = state.items.indexWhere((i) => i.food.id == food.id);
    final list = List<CartItem>.from(state.items);
    if (idx >= 0) {
      list[idx] = list[idx].copyWith(quantity: list[idx].quantity + qty);
    } else {
      list.add(CartItem(food: food, quantity: qty));
    }
    state = state.copyWith(items: list);
    _save();
  }

  void removeItem(String foodId) {
    state = state.copyWith(
      items: state.items.where((i) => i.food.id != foodId).toList(),
    );
    _save();
  }

  void updateQty(String foodId, int qty) {
    if (qty <= 0) { removeItem(foodId); return; }
    state = state.copyWith(
      items: state.items.map((i) => i.food.id == foodId ? i.copyWith(quantity: qty) : i).toList(),
    );
    _save();
  }

  void applyPromo(String code) {
    const promos = {'FOODY10': 0.10, 'HUNGRY20': 0.20, 'FIRST15': 0.15, 'SAVE30': 0.30};
    final d = promos[code.toUpperCase()];
    if (d != null) state = state.copyWith(promoCode: code, promoDiscount: d);
  }

  void removePromo() => state = CartState(items: state.items, deliveryAddress: state.deliveryAddress);

  void setAddress(String address) => state = state.copyWith(deliveryAddress: address);

  void clearCart() { state = const CartState(); _save(); }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) => CartNotifier());
final cartCountProvider  = Provider<int>((ref)    => ref.watch(cartProvider).itemCount);
final cartTotalProvider  = Provider<double>((ref)  => ref.watch(cartProvider).total);
