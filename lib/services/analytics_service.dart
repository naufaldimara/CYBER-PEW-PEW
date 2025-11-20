import '../models/analytics.dart';
import '../models/user.dart';
import 'order_service.dart';
import 'product_service.dart';
import 'auth_service.dart';

class AnalyticsService {
  final OrderService _orderService = OrderService();
  final ProductService _productService = ProductService();

  Future<AnalyticsData> getAnalyticsData() async {
    try {
      final authService = AuthService();
      // Get all data
      final orders = await _orderService.getAllOrders();
      final products = await _productService.getProducts();
      final users = await authService.getAllUsers(forceRefresh: true);

      // Calculate totals
      final totalRevenue = orders
          .where((order) => order.status == 'completed')
          .fold(0.0, (sum, order) => sum + order.totalAmount);

      final totalOrders = orders.length;
      final totalUsers = users.where((user) => user.role == 'user').length;
      final totalProducts = products.length;

      // Generate weekly sales data (mock data for demo)
      final weeklySales = _generateWeeklySalesData();

      // Find low stock products (stock < 10)
      final lowStockProducts = products
          .where((product) => product.stock < 10)
          .map((product) => '${product.name} (${product.stock} tersisa)')
          .toList();

      return AnalyticsData(
        totalRevenue: totalRevenue,
        totalOrders: totalOrders,
        totalUsers: totalUsers,
        totalProducts: totalProducts,
        weeklySales: weeklySales,
        lowStockProducts: lowStockProducts,
      );
    } catch (e) {
      throw Exception('Failed to load analytics data: $e');
    }
  }

  List<SalesData> _generateWeeklySalesData() {
    // Mock weekly sales data
    final now = DateTime.now();
    return List.generate(7, (index) {
      final date = now.subtract(Duration(days: 6 - index));
      final revenue = (index + 1) * 50000.0 + (index * 10000.0); // Mock revenue
      final orders = index + 2; // Mock order count
      return SalesData(
        date: '${date.day}/${date.month}',
        revenue: revenue,
        orders: orders,
      );
    });
  }

  Future<List<User>> getAllUsers() async {
    try {
      final authService = AuthService();
      final users = await authService.getAllUsers(forceRefresh: true);
      return users.where((user) => user.role == 'user').toList();
    } catch (e) {
      throw Exception('Failed to load users: $e');
    }
  }

  Future<void> deactivateUser(String userId) async {
    try {
      final authService = AuthService();
      await authService.deleteUser(userId);
    } catch (e) {
      throw Exception('Failed to deactivate user: $e');
    }
  }
}
