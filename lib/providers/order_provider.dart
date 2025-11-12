import 'package:flutter/foundation.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';

class OrderProvider with ChangeNotifier {
  final OrderService _orderService = OrderService();
  List<OrderModel> _orders = [];
  bool _isLoading = false;

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;

  Future<void> loadUserOrders(String userId) async {
    _isLoading = true;
    notifyListeners();

    _orders = await _orderService.getUserOrders(userId);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadAllOrders() async {
    _isLoading = true;
    notifyListeners();

    _orders = await _orderService.getAllOrders();
    _isLoading = false;
    notifyListeners();
  }

  Future<String> createOrder({
    required String userId,
    required String userName,
    required String userPhone,
    required String userEmail,
    required List<OrderItem> items,
    required double deliveryFee,
    required bool requiresDelivery,
    String? deliveryAddress,
    Map<String, double>? deliveryLocation,
    String? notes,
  }) async {
    final orderId = await _orderService.createOrder(
      userId: userId,
      userName: userName,
      userPhone: userPhone,
      userEmail: userEmail,
      items: items,
      deliveryFee: deliveryFee,
      requiresDelivery: requiresDelivery,
      deliveryAddress: deliveryAddress,
      deliveryLocation: deliveryLocation,
      notes: notes,
    );

    await loadAllOrders();
    return orderId;
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await _orderService.updateOrderStatus(orderId, status);
    await loadAllOrders();
  }

  Future<void> updatePaymentStatus(String orderId, PaymentStatus status) async {
    await _orderService.updatePaymentStatus(orderId, status);
    await loadAllOrders();
  }
}


