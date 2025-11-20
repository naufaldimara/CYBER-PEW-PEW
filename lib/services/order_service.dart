import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/order.dart';
import 'notification_service.dart';

class OrderService {
  static const String baseUrl = 'https://691f2887bb52a1db22c0b2e8.mockapi.io/orders';

  Uri _buildUri([String? id]) {
    if (id == null) return Uri.parse(baseUrl);
    return Uri.parse('$baseUrl/$id');
  }

  Map<String, dynamic> _orderPayload({
    required String userId,
    required String userName,
    required String userPhone,
    required List<OrderItem> items,
    required double totalAmount,
    required String status,
    required String deliveryMethod,
    required String paymentMethod,
    String? address,
    double? latitude,
    double? longitude,
    DateTime? orderDate,
  }) {
    return {
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'items': items.map((item) => item.toJson()).toList(),
      'totalAmount': totalAmount,
      'status': status,
      'orderDate': (orderDate ?? DateTime.now()).toIso8601String(),
      'deliveryMethod': deliveryMethod,
      'paymentMethod': paymentMethod,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  Future<List<Order>> getAllOrders() async {
    try {
      final response = await http.get(_buildUri());
      if (response.statusCode != 200) {
        throw Exception('Gagal memuat pesanan (${response.statusCode})');
      }
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => Order.fromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to load orders: $e');
    }
  }

  Future<List<Order>> getOrdersByUserId(String userId) async {
    try {
      final uri = Uri.parse('$baseUrl?userId=$userId');
      final response = await http.get(uri);
      if (response.statusCode != 200) {
        throw Exception('Gagal memuat pesanan pengguna (${response.statusCode})');
      }
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => Order.fromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to load orders: $e');
    }
  }

  Future<Order> getOrderById(String orderId) async {
    try {
      final response = await http.get(_buildUri(orderId));
      if (response.statusCode != 200) {
        throw Exception('Pesanan tidak ditemukan (${response.statusCode})');
      }
      final Map<String, dynamic> data = jsonDecode(response.body);
      return Order.fromJson(data);
    } catch (e) {
      throw Exception('Failed to load order: $e');
    }
  }

  Future<Order> createOrder(
    String userId,
    String userName,
    String userPhone,
    List<OrderItem> items, {
    String deliveryMethod = 'pickup',
    String paymentMethod = 'cod',
    String? address,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final totalAmount = items.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
      final payload = _orderPayload(
        userId: userId,
        userName: userName,
        userPhone: userPhone,
        items: items,
        totalAmount: totalAmount,
        status: paymentMethod == 'cod' ? 'pending' : 'paid',
        deliveryMethod: deliveryMethod,
        paymentMethod: paymentMethod,
        address: address,
        latitude: latitude,
        longitude: longitude,
      );

      final response = await http.post(
        _buildUri(),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode != 201 && response.statusCode != 200) {
        throw Exception('Gagal membuat pesanan (${response.statusCode})');
      }

      final Map<String, dynamic> data = jsonDecode(response.body);
      final newOrder = Order.fromJson(data);

      if (paymentMethod != 'cod') {
        await _sendPaymentNotificationToAdmin(newOrder);
      }

      return newOrder;
    } catch (e) {
      throw Exception('Failed to create order: $e');
    }
  }

  Future<Order> updateOrderStatus(String orderId, String status) async {
    try {
      final existingOrder = await getOrderById(orderId);
      final payload = _orderPayload(
        userId: existingOrder.userId,
        userName: existingOrder.userName,
        userPhone: existingOrder.userPhone,
        items: existingOrder.items,
        totalAmount: existingOrder.totalAmount,
        status: status,
        deliveryMethod: existingOrder.deliveryMethod,
        paymentMethod: existingOrder.paymentMethod,
        address: existingOrder.address,
        latitude: existingOrder.latitude,
        longitude: existingOrder.longitude,
        orderDate: existingOrder.orderDate,
      );

      final response = await http.put(
        _buildUri(orderId),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode != 200) {
        throw Exception('Gagal memperbarui pesanan (${response.statusCode})');
      }

      final Map<String, dynamic> data = jsonDecode(response.body);
      final updatedOrder = Order.fromJson(data);

      await _sendOrderStatusNotification(updatedOrder);
      return updatedOrder;
    } catch (e) {
      throw Exception('Failed to update order status: $e');
    }
  }

  // Send notification for order status updates
  Future<void> _sendOrderStatusNotification(Order order) async {
    final notificationService = NotificationService();

    String title;
    String body;

    switch (order.status) {
      case 'confirmed':
        title = 'Pesanan Dikonfirmasi';
        body = 'Pesanan #${order.id} telah dikonfirmasi dan sedang diproses.';
        break;
      case 'preparing':
        title = 'Pesanan Sedang Dipersiapkan';
        body = 'Pesanan #${order.id} sedang dipersiapkan untuk pengiriman.';
        break;
      case 'ready':
        title = 'Pesanan Siap Diambil';
        body = 'Pesanan #${order.id} sudah siap diambil di toko.';
        break;
      case 'shipped':
        title = 'Pesanan Sedang Dikirim';
        body = 'Pesanan #${order.id} sedang dalam perjalanan menuju alamat Anda.';
        break;
      case 'delivered':
        title = 'Pesanan Telah Sampai';
        body = 'Pesanan #${order.id} telah sampai di alamat tujuan.';
        break;
      case 'cancelled':
        title = 'Pesanan Dibatalkan';
        body = 'Pesanan #${order.id} telah dibatalkan.';
        break;
      default:
        title = 'Update Status Pesanan';
        body = 'Status pesanan #${order.id} telah diperbarui menjadi ${order.status}.';
    }

    await notificationService.showOrderStatusNotification(
      title,
      body,
      {'orderId': order.id, 'status': order.status},
    );
  }

  // Send notification to admin when payment is made
  Future<void> _sendPaymentNotificationToAdmin(Order order) async {
    final notificationService = NotificationService();

    final title = 'Pembayaran Baru Diterima';
    final body = 'Pengguna ${order.userName} telah melakukan pembayaran untuk pesanan #${order.id} sebesar Rp${order.totalAmount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    )}';

    await notificationService.showOrderStatusNotification(
      title,
      body,
      {'orderId': order.id, 'type': 'payment', 'amount': order.totalAmount},
    );
  }
}
