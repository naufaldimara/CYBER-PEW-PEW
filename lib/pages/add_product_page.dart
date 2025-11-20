import 'package:flutter/material.dart';
import '../services/product_service.dart';
import '../models/product.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController stockController = TextEditingController();
  final TextEditingController categoryController = TextEditingController();
  final TextEditingController unitController = TextEditingController();
  bool isLoading = false;

  // Predefined egg images
  final List<Map<String, String>> eggImages = [
    {'name': 'Telur Ayam 1', 'path': 'assets/images/telur.jpg'},
    {'name': 'Telur Ayam 2', 'path': 'assets/images/telur2.jpg'},
    {'name': 'Telur Ayam 3', 'path': 'assets/images/telur3.jpg'},
    {'name': 'Telur Bebek 1', 'path': 'assets/images/telur_bebek1.jpg'},
    {'name': 'Telur Bebek 2', 'path': 'assets/images/telur_bebek2.jpg'},
    {'name': 'Telur Puyuh 1', 'path': 'assets/images/telur_puyuh1.jpg'},
    {'name': 'Telur Puyuh 2', 'path': 'assets/images/telur_puyuh2.jpg'},
    {'name': 'Chicken', 'path': 'assets/images/chiken.jpg'},
  ];

  String selectedImagePath = 'assets/images/telur.jpg';

  @override
  void initState() {
    super.initState();
    // Default values
    categoryController.text = 'ayam';
    unitController.text = 'kg';
  }

  void addProduct() async {
    if (nameController.text.isEmpty ||
        descriptionController.text.isEmpty ||
        priceController.text.isEmpty ||
        stockController.text.isEmpty ||
        categoryController.text.isEmpty ||
        unitController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap isi semua kolom')),
      );
      return;
    }

    final price = double.tryParse(priceController.text);
    final stock = int.tryParse(stockController.text);

    if (price == null || stock == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harga atau nilai stok tidak valid')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final productService = ProductService();
      final newProduct = Product(
        id: '', // Will be set by service
        name: nameController.text,
        description: descriptionController.text,
        price: price,
        stock: stock,
        imageUrl: selectedImagePath,
        category: categoryController.text,
        unit: unitController.text,
      );

      await productService.addProduct(newProduct);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk berhasil ditambahkan')),
      );

      Navigator.pop(context, true); // Go back to admin home
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menambahkan produk: $e')),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Produk Baru'),
        backgroundColor: const Color(0xFF27AE60),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Produk',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(
                labelText: 'Harga (Rp)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: stockController,
              decoration: const InputDecoration(
                labelText: 'Jumlah Stok',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            // Image Selection Dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(4),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedImagePath,
                  isExpanded: true,
                  items: eggImages.map((image) {
                    return DropdownMenuItem<String>(
                      value: image['path'],
                      child: Row(
                        children: [
                          Image.asset(
                            image['path']!,
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                          ),
                          const SizedBox(width: 12),
                          Text(image['name']!),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedImagePath = value!;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pilih Gambar Produk',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: unitController,
              decoration: const InputDecoration(
                labelText: 'Satuan',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : addProduct,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF667EEA),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Tambah Produk',
                        style: TextStyle(fontSize: 18),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
