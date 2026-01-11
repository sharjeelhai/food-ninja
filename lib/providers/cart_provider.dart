import 'package:flutter/foundation.dart';
import 'dart:convert';
import '../models/cart_item_model.dart';
import '../models/menu_item_model.dart';
import '../core/services/storage_service.dart';
import '../core/constants/app_constants.dart';

class CartProvider with ChangeNotifier {
  List<CartItemModel> _items = [];
  String? _restaurantId;
  String? _restaurantName;

  List<CartItemModel> get items => _items;
  String? get restaurantId => _restaurantId;
  String? get restaurantName => _restaurantName;
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  bool get isEmpty => _items.isEmpty;

  double get subTotal => _items.fold(0, (sum, item) => sum + item.totalPrice);

  double get deliveryFee => isEmpty ? 0 : AppConstants.deliveryFee;

  double get total => subTotal + deliveryFee;

  CartProvider() {
    _loadCart();
  }

  Future<void> _loadCart() async {
    try {
      final cartJson = StorageService.getCart();
      if (cartJson != null) {
        final data = json.decode(cartJson);
        _restaurantId = data['restaurantId'];
        _restaurantName = data['restaurantName'];
        _items = (data['items'] as List)
            .map((item) => CartItemModel.fromJson(item))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      print('Error loading cart: $e');
    }
  }

  Future<void> _saveCart() async {
    try {
      final data = {
        'restaurantId': _restaurantId,
        'restaurantName': _restaurantName,
        'items': _items.map((item) => item.toJson()).toList(),
      };
      await StorageService.saveCart(json.encode(data));
    } catch (e) {
      print('Error saving cart: $e');
    }
  }

  bool addItem({
    required MenuItemModel menuItem,
    required String restaurantId,
    required String restaurantName,
    int quantity = 1,
    String? notes,
  }) {
    // Check if cart has items from different restaurant
    if (_restaurantId != null && _restaurantId != restaurantId) {
      return false; // Need to clear cart first
    }

    _restaurantId = restaurantId;
    _restaurantName = restaurantName;

    // Check if item already exists
    final existingIndex = _items.indexWhere(
      (item) => item.menuItem.id == menuItem.id,
    );

    if (existingIndex != -1) {
      _items[existingIndex] = _items[existingIndex].copyWith(
        quantity: _items[existingIndex].quantity + quantity,
        notes: notes ?? _items[existingIndex].notes,
      );
    } else {
      _items.add(CartItemModel(
        menuItem: menuItem,
        quantity: quantity,
        notes: notes,
      ),);
    }

    _saveCart();
    notifyListeners();
    return true;
  }

  void updateQuantity(String menuItemId, int quantity) {
    if (quantity <= 0) {
      removeItem(menuItemId);
      return;
    }

    final index = _items.indexWhere(
      (item) => item.menuItem.id == menuItemId,
    );

    if (index != -1) {
      _items[index] = _items[index].copyWith(quantity: quantity);
      _saveCart();
      notifyListeners();
    }
  }

  void removeItem(String menuItemId) {
    _items.removeWhere((item) => item.menuItem.id == menuItemId);

    if (_items.isEmpty) {
      _restaurantId = null;
      _restaurantName = null;
    }

    _saveCart();
    notifyListeners();
  }

  void updateNotes(String menuItemId, String notes) {
    final index = _items.indexWhere(
      (item) => item.menuItem.id == menuItemId,
    );

    if (index != -1) {
      _items[index] = _items[index].copyWith(notes: notes);
      _saveCart();
      notifyListeners();
    }
  }

  Future<void> clear() async {
    _items.clear();
    _restaurantId = null;
    _restaurantName = null;
    await StorageService.clearCart();
    notifyListeners();
  }

  int getItemQuantity(String menuItemId) {
    final item = _items.firstWhere(
      (item) => item.menuItem.id == menuItemId,
      orElse: () => CartItemModel(
        menuItem: MenuItemModel(
          id: '',
          restaurantId: '',
          name: '',
          price: 0,
        ),
        quantity: 0,
      ),
    );
    return item.quantity;
  }
}
