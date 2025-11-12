
class OrderModel {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final String userEmail;
  final List<OrderItem> items;
  final double totalAmount;
  final double deliveryFee;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? deliveryAddress;
  final Map<String, double>? deliveryLocation;
  final bool requiresDelivery;
  final String? notes;
  final PaymentStatus paymentStatus;

  OrderModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.userEmail,
    required this.items,
    required this.totalAmount,
    required this.deliveryFee,
    required this.status,
    required this.createdAt,
    this.completedAt,
    this.deliveryAddress,
    this.deliveryLocation,
    required this.requiresDelivery,
    this.notes,
    required this.paymentStatus,
  });

  double get grandTotal => totalAmount + deliveryFee;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'userEmail': userEmail,
      'items': items.map((item) => item.toJson()).toList(),
      'totalAmount': totalAmount,
      'deliveryFee': deliveryFee,
      'status': status.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'deliveryAddress': deliveryAddress,
      'deliveryLocation': deliveryLocation,
      'requiresDelivery': requiresDelivery,
      'notes': notes,
      'paymentStatus': paymentStatus.toString().split('.').last,
    };
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      userPhone: json['userPhone'] ?? '',
      userEmail: json['userEmail'] ?? '',
      items: (json['items'] as List<dynamic>?)
              ?.map((item) => OrderItem.fromJson(item))
              .toList() ??
          [],
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      deliveryFee: (json['deliveryFee'] ?? 0).toDouble(),
      status: OrderStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => OrderStatus.pending,
      ),
      createdAt: DateTime.parse(json['createdAt']),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : null,
      deliveryAddress: json['deliveryAddress'],
      deliveryLocation: json['deliveryLocation'] != null
          ? Map<String, double>.from(json['deliveryLocation'])
          : null,
      requiresDelivery: json['requiresDelivery'] ?? false,
      notes: json['notes'],
      paymentStatus: PaymentStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['paymentStatus'],
        orElse: () => PaymentStatus.pending,
      ),
    );
  }
}

class OrderItem {
  final String serviceId;
  final String serviceName;
  final int quantity;
  final double price;

  OrderItem({
    required this.serviceId,
    required this.serviceName,
    required this.quantity,
    required this.price,
  });

  double get total => quantity * price;

  Map<String, dynamic> toJson() {
    return {
      'serviceId': serviceId,
      'serviceName': serviceName,
      'quantity': quantity,
      'price': price,
    };
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      serviceId: json['serviceId'] ?? '',
      serviceName: json['serviceName'] ?? '',
      quantity: json['quantity'] ?? 1,
      price: (json['price'] ?? 0).toDouble(),
    );
  }
}

enum OrderStatus {
  pending,
  confirmed,
  inProgress,
  washing,
  drying,
  ironing,
  completed,
  readyForPickup,
  outForDelivery,
  delivered,
  cancelled,
}

extension OrderStatusExtension on OrderStatus {
  bool get canCancel {
    return this == OrderStatus.pending ||
        this == OrderStatus.confirmed;
  }

  bool get isCompleted {
    return this == OrderStatus.completed ||
        this == OrderStatus.delivered;
  }

  bool get isCancelled {
    return this == OrderStatus.cancelled;
  }
}

enum PaymentStatus {
  pending,
  paid,
  failed,
  refunded,
}

