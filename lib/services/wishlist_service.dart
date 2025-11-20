import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';

class WishlistService {
  static const String _wishlistKey = 'wishlist';

  Future<List<Product>> getWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final wishlistJson = prefs.getStringList(_wishlistKey) ?? [];
    return wishlistJson.map((json) => Product.fromJson(jsonDecode(json))).toList();
  }

  Future<void> addToWishlist(Product product) async {
    final prefs = await SharedPreferences.getInstance();
    final wishlist = await getWishlist();

    // Check if product already exists
    if (!wishlist.any((p) => p.id == product.id)) {
      wishlist.add(product);
      final wishlistJson = wishlist.map((p) => jsonEncode(p.toJson())).toList();
      await prefs.setStringList(_wishlistKey, wishlistJson);
    }
  }

  Future<void> removeFromWishlist(String productId) async {
    final prefs = await SharedPreferences.getInstance();
    final wishlist = await getWishlist();
    wishlist.removeWhere((p) => p.id == productId);
    final wishlistJson = wishlist.map((p) => jsonEncode(p.toJson())).toList();
    await prefs.setStringList(_wishlistKey, wishlistJson);
  }

  Future<bool> isInWishlist(String productId) async {
    final wishlist = await getWishlist();
    return wishlist.any((p) => p.id == productId);
  }

  Future<void> clearWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_wishlistKey);
  }
}
