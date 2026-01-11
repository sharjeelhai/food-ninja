import 'package:flutter/foundation.dart';
import '../models/restaurant_model.dart';
import '../models/menu_item_model.dart';
import '../core/services/firebase_service.dart';

class RestaurantProvider with ChangeNotifier {
  List<RestaurantModel> _restaurants = [];
  List<MenuItemModel> _menuItems = [];
  RestaurantModel? _selectedRestaurant;
  bool _isLoading = false;
  String? _errorMessage;

  List<RestaurantModel> get restaurants => _restaurants;
  List<MenuItemModel> get menuItems => _menuItems;
  RestaurantModel? get selectedRestaurant => _selectedRestaurant;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchRestaurants() async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await FirebaseService.restaurantsCollection.get();
      _restaurants = snapshot.docs
          .map((doc) => RestaurantModel.fromFirestore(doc))
          .toList();

      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load restaurants';
      notifyListeners();
    }
  }

  Future<void> fetchMenuItems(String restaurantId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await FirebaseService.menuItemsCollection
          .where('restaurantId', isEqualTo: restaurantId)
          .get();

      _menuItems =
          snapshot.docs.map((doc) => MenuItemModel.fromFirestore(doc)).toList();

      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load menu items';
      notifyListeners();
    }
  }

  void selectRestaurant(RestaurantModel restaurant) {
    _selectedRestaurant = restaurant;
    notifyListeners();
  }

  void clearSelectedRestaurant() {
    _selectedRestaurant = null;
    _menuItems = [];
    notifyListeners();
  }

  List<RestaurantModel> searchRestaurants(String query) {
    if (query.isEmpty) return _restaurants;

    return _restaurants.where((restaurant) {
      return restaurant.name.toLowerCase().contains(query.toLowerCase()) ||
          (restaurant.category?.toLowerCase().contains(query.toLowerCase()) ??
              false) ||
          (restaurant.tags?.any(
                  (tag) => tag.toLowerCase().contains(query.toLowerCase()),) ??
              false);
    }).toList();
  }

  List<MenuItemModel> searchMenuItems(String query) {
    if (query.isEmpty) return _menuItems;

    return _menuItems.where((item) {
      return item.name.toLowerCase().contains(query.toLowerCase()) ||
          (item.description?.toLowerCase().contains(query.toLowerCase()) ??
              false) ||
          (item.category?.toLowerCase().contains(query.toLowerCase()) ?? false);
    }).toList();
  }

  List<MenuItemModel> getMenuItemsByCategory(String category) {
    return _menuItems.where((item) => item.category == category).toList();
  }

  List<String> get categories {
    final categoriesSet = <String>{};
    for (var item in _menuItems) {
      if (item.category != null) {
        categoriesSet.add(item.category!);
      }
    }
    return categoriesSet.toList();
  }
}
