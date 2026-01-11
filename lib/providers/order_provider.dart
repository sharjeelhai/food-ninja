import 'package:flutter/foundation.dart';
import '../models/order_model.dart';
import '../models/cart_item_model.dart';
import '../models/address_model.dart';
import '../core/services/firebase_service.dart';

class OrderProvider with ChangeNotifier {
  List<OrderModel> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchOrders(String userId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await FirebaseService.ordersCollection
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      _orders =
          snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList();

      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load orders';
      notifyListeners();
    }
  }

  Future<String?> createOrder({
    required String userId,
    required String restaurantId,
    required String restaurantName,
    required List<CartItemModel> items,
    required double subTotal,
    required double deliveryFee,
    required AddressModel address,
    String? notes,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final order = OrderModel(
        userId: userId,
        restaurantId: restaurantId,
        restaurantName: restaurantName,
        items: items,
        subTotal: subTotal,
        deliveryFee: deliveryFee,
        total: subTotal + deliveryFee,
        addressSnapshot: address,
        status: OrderStatus.placed,
        notes: notes,
        createdAt: DateTime.now(),
      );

      final docRef = await FirebaseService.ordersCollection.add(order.toJson());

      _isLoading = false;
      _errorMessage = null;
      notifyListeners();

      return docRef.id;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to create order';
      notifyListeners();
      return null;
    }
  }

  Future<OrderModel?> getOrderById(String orderId) async {
    try {
      final doc = await FirebaseService.ordersCollection.doc(orderId).get();
      if (doc.exists) {
        return OrderModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      _errorMessage = 'Failed to load order';
      notifyListeners();
      return null;
    }
  }

  List<OrderModel> getOrdersByStatus(OrderStatus status) {
    return _orders.where((order) => order.status == status).toList();
  }

  List<OrderModel> get activeOrders {
    return _orders
        .where((order) =>
            order.status != OrderStatus.delivered &&
            order.status != OrderStatus.cancelled,)
        .toList();
  }

  List<OrderModel> get completedOrders {
    return _orders
        .where((order) =>
            order.status == OrderStatus.delivered ||
            order.status == OrderStatus.cancelled,)
        .toList();
  }
}
