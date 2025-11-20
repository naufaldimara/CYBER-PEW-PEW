import 'dart:convert';

class Order {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final List<OrderItem> items;
  final double totalAmount;
  final String status; // 'pending', 'confirmed', 'shipped', 'delivered', 'cancelled'
  final DateTime orderDate;
  final String deliveryMethod;
  final String paymentMethod; // Always 'cod' (cash on delivery)
  final String? address;
  final double? latitude;
  final double? longitude;

  Order({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.orderDate,
    required this.deliveryMethod,
    this.paymentMethod = 'cod', // Default to COD
    this.address,
    this.latitude,
    this.longitude,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'items': items.map((item) => item.toJson()).toList(),
      'totalAmount': totalAmount,
      'status': status,
      'orderDate': orderDate.toIso8601String(),
      'deliveryMethod': deliveryMethod,
      'paymentMethod': paymentMethod,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  // Create from JSON
  factory Order.fromJson(Map<String, dynamic> json) {
    List<dynamic> parseItems(dynamic rawItems) {
      if (rawItems == null) return [];
      if (rawItems is String) {
        try {
          final decoded = jsonDecode(rawItems);
          if (decoded is List<dynamic>) {
            return decoded;
          }
        } catch (_) {
          return [];
        }
      }
      if (rawItems is List<dynamic>) {
        return rawItems;
      }
      return [];
    }

    double parseAmount(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0.0;
    }

    DateTime parseDate(dynamic value) {
      if (value == null) return DateTime.now();
      final parsed = DateTime.tryParse(value.toString());
      return parsed ?? DateTime.now();
    }

    return Order(
      id: (json['id'] ?? '').toString(),
      userId: (json['userId'] ?? '').toString(),
      userName: (json['userName'] ?? '').toString(),
      userPhone: (json['userPhone'] ?? '').toString(),
      items: parseItems(json['items'])
          .map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalAmount: parseAmount(json['totalAmount']),
      status: (json['status'] ?? 'pending').toString(),
      orderDate: parseDate(json['orderDate'] ?? json['createdAt']),
      deliveryMethod: (json['deliveryMethod'] ?? 'pickup').toString(),
      paymentMethod: (json['paymentMethod'] ?? 'cod').toString(),
      address: json['address']?.toString(),
      latitude: json['latitude'] != null
          ? double.tryParse(json['latitude'].toString())
          : null,
      longitude: json['longitude'] != null
          ? double.tryParse(json['longitude'].toString())
          : null,
    );
  }

  // Getter for total price (including delivery cost)
  double get totalPrice => totalAmount;
}

class OrderItem {
  final String productId;
  final String productName;
  final double price;
  final int quantity;
  final String imageUrl;
  final dynamic product;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.imageUrl,
    this.product,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'price': price,
      'quantity': quantity,
      'imageUrl': imageUrl,
    };
  }

  // Create from JSON
  factory OrderItem.fromJson(Map<String, dynamic> json) {
    double parsePrice(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0.0;
    }

    return OrderItem(
      productId: (json['productId'] ?? '').toString(),
      productName: (json['productName'] ?? '').toString(),
      price: parsePrice(json['price']),
      quantity: json['quantity'] is num
          ? (json['quantity'] as num).toInt()
          : int.tryParse(json['quantity'].toString()) ?? 0,
      imageUrl: (json['imageUrl'] ?? '').toString(),
    );
  }
}
