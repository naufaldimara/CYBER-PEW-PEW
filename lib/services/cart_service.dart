import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartService {
  static const String _cartKey = 'cart_items';

  // Add product to cart
  Future<void> addToCart(Product product, {int quantity = 1}) async {
    final prefs = await SharedPreferences.getInstance();
    final cartItems = await getCartItems();

    // Check if product already exists in cart
    final existingIndex = cartItems.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (existingIndex != -1) {
      // Update quantity if product exists
      cartItems[existingIndex].quantity += quantity;
    } else {
      // Add new item to cart
      cartItems.add(CartItem(product: product, quantity: quantity));
    }

    await _saveCartItems(cartItems);
  }

  // Get all cart items
  Future<List<CartItem>> getCartItems() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = prefs.getString(_cartKey);

    if (cartJson == null) return [];

    final List<dynamic> cartData = json.decode(cartJson);
    return cartData.map((item) => CartItem.fromJson(item)).toList();
  }

  // Update quantity of cart item
  Future<void> updateQuantity(String productId, int quantity) async {
    final cartItems = await getCartItems();
    final index = cartItems.indexWhere((item) => item.product.id == productId);

    if (index != -1) {
      if (quantity <= 0) {
        cartItems.removeAt(index);
      } else {
        cartItems[index].quantity = quantity;
      }
      await _saveCartItems(cartItems);
    }
  }

  // Remove item from cart
  Future<void> removeFromCart(String productId) async {
    final cartItems = await getCartItems();
    cartItems.removeWhere((item) => item.product.id == productId);
    await _saveCartItems(cartItems);
  }

  // Clear cart
  Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
  }

  // Get total price
  Future<double> getTotalPrice() async {
    final cartItems = await getCartItems();
    double total = 0.0;
    for (var item in cartItems) {
      total += item.product.price * item.quantity;
    }
    return total;
  }

  // Get total items count
  Future<int> getTotalItemsCount() async {
    final cartItems = await getCartItems();
    int total = 0;
    for (var item in cartItems) {
      total += item.quantity;
    }
    return total;
  }

  // Save cart items to shared preferences
  Future<void> _saveCartItems(List<CartItem> cartItems) async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = json.encode(cartItems.map((item) => item.toJson()).toList());
    await prefs.setString(_cartKey, cartJson);
  }
}
