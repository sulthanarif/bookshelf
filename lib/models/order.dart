import 'dart:convert';

class OrderItem {
  final int bookId;
  final int quantity;

  OrderItem({required this.bookId, required this.quantity});

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      bookId: json['bookId'] is String
          ? int.tryParse(json['bookId']) ?? 0
          : (json['bookId'] ?? json['book_id'] ?? 0) as int,
      quantity: (json['quantity'] ?? 1) as int,
    );
  }
}

class Order {
  final int id;
  final int userId;
  final List<OrderItem> items;
  final double totalPrice;
  final String status;
  final String paymentStatus;
  final String fulfillmentStatus;
  final String paymentMethod;
  final DateTime orderDate;

  Order({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalPrice,
    required this.status,
    required this.paymentStatus,
    required this.fulfillmentStatus,
    required this.paymentMethod,
    required this.orderDate,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    dynamic itemsRaw = json['items'];
    if (itemsRaw is String) {
      try {
        itemsRaw = jsonDecode(itemsRaw);
      } catch (_) {
        itemsRaw = [];
      }
    }
    final rawItems = (itemsRaw as List<dynamic>? ?? [])
        .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
        .toList();

    return Order(
      id: (json['id'] ?? 0) as int,
      userId: (json['userId'] ?? json['user_id'] ?? 0) as int,
      items: rawItems,
      totalPrice: _toDouble(json['totalPrice'] ?? json['total_price']),
      status: (json['status'] ?? 'pending').toString(),
      paymentStatus: (json['paymentStatus'] ?? json['payment_status'] ?? 'pending').toString(),
      fulfillmentStatus: (json['fulfillmentStatus'] ?? json['fulfillment_status'] ?? 'pending').toString(),
      paymentMethod: (json['paymentMethod'] ?? 'gopay').toString(),
      orderDate: DateTime.tryParse(
            (json['orderDate'] ?? json['order_date'] ?? DateTime.now().toIso8601String()).toString(),
          ) ??
          DateTime.now(),
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}
