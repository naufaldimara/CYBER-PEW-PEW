class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String imageUrl;
  final String category;
  final String unit;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.imageUrl,
    required this.category,
    required this.unit,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nama': name,
      'description': description,
      'price': price,
      'stock': stock,
      'imageUrl': imageUrl,
      'category': category,
      'unit': unit,
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    double parsePrice(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0.0;
    }

    int parseStock(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    return Product(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? json['nama'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      price: parsePrice(json['price']),
      stock: parseStock(json['stock']),
      imageUrl: (json['imageUrl'] ?? json['image'] ?? 'assets/images/telur.jpg').toString(),
      category: (json['category'] ?? 'telur').toString(),
      unit: (json['unit'] ?? 'kg').toString(),
    );
  }
}
