import '../models/order_model.dart';

class OrderService {
  final List<OrderModel> _orders = [];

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
    final totalAmount = items.fold<double>(
      0,
      (sum, item) => sum + item.total,
    );

    final order = OrderModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      userName: userName,
      userPhone: userPhone,
      userEmail: userEmail,
      items: items,
      totalAmount: totalAmount,
      deliveryFee: deliveryFee,
      status: OrderStatus.pending,
      createdAt: DateTime.now(),
      requiresDelivery: requiresDelivery,
      deliveryAddress: deliveryAddress,
      deliveryLocation: deliveryLocation,
      notes: notes,
      paymentStatus: PaymentStatus.pending,
    );

    _orders.add(order);
    return order.id;
  }

  Future<List<OrderModel>> getUserOrders(String userId) async {
    return _orders.where((order) => order.userId == userId).toList();
  }

  Future<List<OrderModel>> getAllOrders() async {
    return _orders;
  }

  Future<OrderModel?> getOrderById(String orderId) async {
    try {
      return _orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  Future<void> updateOrderStatus(
    String orderId,
    OrderStatus status,
  ) async {
    final orderIndex = _orders.indexWhere((order) => order.id == orderId);
    if (orderIndex != -1) {
      final order = _orders[orderIndex];
      _orders[orderIndex] = OrderModel(
        id: order.id,
        userId: order.userId,
        userName: order.userName,
        userPhone: order.userPhone,
        userEmail: order.userEmail,
        items: order.items,
        totalAmount: order.totalAmount,
        deliveryFee: order.deliveryFee,
        status: status,
        createdAt: order.createdAt,
        completedAt: status == OrderStatus.completed
            ? DateTime.now()
            : order.completedAt,
        requiresDelivery: order.requiresDelivery,
        deliveryAddress: order.deliveryAddress,
        deliveryLocation: order.deliveryLocation,
        notes: order.notes,
        paymentStatus: order.paymentStatus,
      );
    }
  }

  Future<void> updatePaymentStatus(
    String orderId,
    PaymentStatus status,
  ) async {
    final orderIndex = _orders.indexWhere((order) => order.id == orderId);
    if (orderIndex != -1) {
      final order = _orders[orderIndex];
      _orders[orderIndex] = OrderModel(
        id: order.id,
        userId: order.userId,
        userName: order.userName,
        userPhone: order.userPhone,
        userEmail: order.userEmail,
        items: order.items,
        totalAmount: order.totalAmount,
        deliveryFee: order.deliveryFee,
        status: order.status,
        createdAt: order.createdAt,
        completedAt: order.completedAt,
        requiresDelivery: order.requiresDelivery,
        deliveryAddress: order.deliveryAddress,
        deliveryLocation: order.deliveryLocation,
        notes: order.notes,
        paymentStatus: status,
      );
    }
  }
}


