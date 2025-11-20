 import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() => _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  bool _orderNotifications = true;
  bool _promotionNotifications = true;
  bool _generalNotifications = true;

  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    // Load saved notification preferences
    // For demo purposes, we'll use default values
    setState(() {
      _orderNotifications = true;
      _promotionNotifications = true;
      _generalNotifications = true;
    });
  }

  Future<void> _updateOrderNotifications(bool value) async {
    setState(() {
      _orderNotifications = value;
    });

    if (value) {
      await _notificationService.subscribeToTopic('orders');
    } else {
      await _notificationService.unsubscribeFromTopic('orders');
    }
  }

  Future<void> _updatePromotionNotifications(bool value) async {
    setState(() {
      _promotionNotifications = value;
    });

    if (value) {
      await _notificationService.subscribeToTopic('promotions');
    } else {
      await _notificationService.unsubscribeFromTopic('promotions');
    }
  }

  Future<void> _updateGeneralNotifications(bool value) async {
    setState(() {
      _generalNotifications = value;
    });

    if (value) {
      await _notificationService.subscribeToTopic('general');
    } else {
      await _notificationService.unsubscribeFromTopic('general');
    }
  }

  Future<void> _testNotification() async {
    await _notificationService.showOrderStatusNotification(
      'Test Notifikasi',
      'Ini adalah notifikasi uji coba untuk memastikan sistem notifikasi berfungsi dengan baik.',
      {'test': true},
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notifikasi test telah dikirim')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Notifikasi'),
        backgroundColor: const Color(0xFFFFD700),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Kelola Notifikasi',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pilih jenis notifikasi yang ingin Anda terima',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),

          // Order Notifications
          Card(
            child: SwitchListTile(
              title: const Text('Notifikasi Pesanan'),
              subtitle: const Text('Update status pesanan, konfirmasi, dan pengiriman'),
              value: _orderNotifications,
              onChanged: _updateOrderNotifications,
              secondary: const Icon(Icons.shopping_cart, color: Color(0xFF667EEA)),
            ),
          ),

          const SizedBox(height: 16),

          // Promotion Notifications
          Card(
            child: SwitchListTile(
              title: const Text('Notifikasi Promosi'),
              subtitle: const Text('Diskon, flash sale, dan penawaran spesial'),
              value: _promotionNotifications,
              onChanged: _updatePromotionNotifications,
              secondary: const Icon(Icons.local_offer, color: Colors.orange),
            ),
          ),

          const SizedBox(height: 16),

          // General Notifications
          Card(
            child: SwitchListTile(
              title: const Text('Notifikasi Umum'),
              subtitle: const Text('Pengumuman penting dan informasi aplikasi'),
              value: _generalNotifications,
              onChanged: _updateGeneralNotifications,
              secondary: const Icon(Icons.notifications, color: Colors.blue),
            ),
          ),

          const SizedBox(height: 32),

          // Test Notification Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _testNotification,
              icon: const Icon(Icons.notifications_active),
              label: const Text('Test Notifikasi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF27AE60),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            'Catatan: Untuk menerima notifikasi push, pastikan aplikasi memiliki izin notifikasi di pengaturan perangkat Anda.',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
