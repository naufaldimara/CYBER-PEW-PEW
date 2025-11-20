import 'notification_service.dart';

class PromotionService {
  static final PromotionService _instance = PromotionService._internal();
  factory PromotionService() => _instance;
  PromotionService._internal();

  final NotificationService _notificationService = NotificationService();

  // Send promotional notifications
  Future<void> sendPromotionNotification(String title, String body) async {
    await _notificationService.showPromotionNotification(title, body);
  }

  // Send flash sale notification
  Future<void> sendFlashSaleNotification(String productName, double discountPercent) async {
    final title = 'Flash Sale!';
    final body = 'Diskon ${discountPercent.toStringAsFixed(0)}% untuk $productName. Buruan sebelum habis!';
    await sendPromotionNotification(title, body);
  }

  // Send new product notification
  Future<void> sendNewProductNotification(String productName) async {
    final title = 'Produk Baru!';
    final body = '$productName sekarang tersedia di toko kami.';
    await sendPromotionNotification(title, body);
  }

  // Send restock notification for wishlist items
  Future<void> sendRestockNotification(String productName) async {
    final title = 'Stok Tersedia Kembali!';
    final body = '$productName yang Anda wishlist sekarang tersedia kembali.';
    await sendPromotionNotification(title, body);
  }

  // Send general promotional message
  Future<void> sendGeneralPromotion(String message) async {
    final title = 'Promosi Spesial';
    await sendPromotionNotification(title, message);
  }

  // Schedule promotional notifications (mock implementation)
  Future<void> schedulePromotion(String title, String body, DateTime scheduleTime) async {
    // In a real implementation, this would use a scheduling service
    // For now, we'll just send it immediately for demo purposes
    await sendPromotionNotification(title, body);
  }
}
