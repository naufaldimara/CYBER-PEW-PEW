 import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/user.dart';
import '../models/order.dart';
import '../services/order_service.dart';

class DeliveryPage extends StatefulWidget {
  final User user;
  final Order order;

  const DeliveryPage({super.key, required this.user, required this.order});

  @override
  State<DeliveryPage> createState() => _DeliveryPageState();
}

class _DeliveryPageState extends State<DeliveryPage> {
  final TextEditingController addressController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  String selectedDeliveryMethod = 'pickup';
  double? latitude;
  double? longitude;
  bool isGettingLocation = false;

  String _formatPrice(double price) {
    return price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
  }

  final List<Map<String, dynamic>> deliveryMethods = [
    {
      'id': 'pickup',
      'name': 'Pickup di Toko',
      'description': 'Ambil pesanan di toko kami',
      'cost': 0,
      'icon': Icons.store,
      'location': 'Jl. Jati Metro, Kota Ternate\nJam Operasional: 08:00 - 17:00 WIB',
    },
    {
      'id': 'delivery',
      'name': 'Delivery',
      'description': 'Antar ke alamat Anda',
      'cost': 10000,
      'icon': Icons.delivery_dining,
      'location': null,
    },
  ];

  double get deliveryCost {
    final method = deliveryMethods.firstWhere((m) => m['id'] == selectedDeliveryMethod);
    return method['cost'].toDouble();
  }

  double get totalPrice {
    return widget.order.totalPrice + deliveryCost;
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      isGettingLocation = true;
    });

    try {
      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Izin lokasi ditolak')),
          );
          setState(() {
            isGettingLocation = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Izin lokasi ditolak secara permanen')),
        );
        setState(() {
          isGettingLocation = false;
        });
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        latitude = position.latitude;
        longitude = position.longitude;
        addressController.text = 'Lat: ${position.latitude.toStringAsFixed(6)}, Lng: ${position.longitude.toStringAsFixed(6)}';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lokasi berhasil diperoleh')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mendapatkan lokasi: $e')),
      );
    } finally {
      setState(() {
        isGettingLocation = false;
      });
    }
  }

  void _confirmOrder() async {
    if (selectedDeliveryMethod == 'delivery' && addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan masukkan alamat pengiriman')),
      );
      return;
    }

    try {
      // Create the order using OrderService
      final orderService = OrderService();
      final orderItems = widget.order.items.map((item) {
        return OrderItem(
          productId: item.productId,
          productName: item.productName,
          price: item.price,
          quantity: item.quantity,
          imageUrl: item.imageUrl,
        );
      }).toList();

      final confirmedOrder = await orderService.createOrder(
        widget.user.id,
        widget.user.name,
        widget.user.phone ?? '',
        orderItems,
        deliveryMethod: selectedDeliveryMethod,
        paymentMethod: 'cod', // Always COD
        address: selectedDeliveryMethod == 'delivery' ? addressController.text : null,
        latitude: latitude,
        longitude: longitude,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pesanan berhasil dikonfirmasi!')),
      );

      // Navigate back to user home page
      Navigator.of(context).pushNamedAndRemoveUntil('/user_home', (route) => false, arguments: widget.user);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengkonfirmasi pesanan: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengiriman & Pembayaran'),
        backgroundColor: const Color(0xFFFFD700),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ringkasan Pesanan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...widget.order.items.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${item.productName} x${item.quantity}'),
                          Text('Rp${_formatPrice(item.price * item.quantity)}'),
                        ],
                      ),
                    )),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal'),
                        Text('Rp${_formatPrice(widget.order.totalPrice)}'),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Delivery Method
            const Text(
              'Metode Pengiriman',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...deliveryMethods.map((method) => Card(
              child: RadioListTile<String>(
                title: Text(method['name']),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(method['description']),
                    if (method['location'] != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        method['location'],
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
                secondary: Icon(method['icon']),
                value: method['id'],
                groupValue: selectedDeliveryMethod,
                onChanged: (value) {
                  setState(() {
                    selectedDeliveryMethod = value!;
                  });
                },
              ),
            )),

            const SizedBox(height: 24),

            // Delivery Address (if delivery selected)
            if (selectedDeliveryMethod == 'delivery') ...[
              const Text(
                'Alamat Pengiriman',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: addressController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Masukkan alamat pengiriman Anda',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              // Location Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isGettingLocation ? null : _getCurrentLocation,
                  icon: isGettingLocation
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.location_on),
                  label: Text(isGettingLocation ? 'Mengambil Lokasi...' : 'Gunakan Lokasi Saat Ini'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF27AE60),
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Catatan pengiriman (opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Payment Method - Always COD
            const Text(
              'Metode Pembayaran',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                title: const Text('Cash on Delivery (COD)'),
                subtitle: const Text('Bayar saat pesanan sampai'),
                leading: const Icon(Icons.money),
                trailing: const Icon(Icons.check_circle, color: Colors.green),
              ),
            ),

            const SizedBox(height: 24),

            // Total
            Card(
              color: const Color(0xFFFFD700).withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal'),
                        Text('Rp${_formatPrice(widget.order.totalPrice)}'),
                      ],
                    ),
                    if (deliveryCost > 0) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                        const Text('Biaya Pengiriman'),
                          Text('Rp${_formatPrice(deliveryCost)}'),
                        ],
                      ),
                    ],
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Rp${_formatPrice(totalPrice)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF27AE60),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Confirm Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _confirmOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF27AE60),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text(
                  'Konfirmasi Pesanan',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
