class SalesData {
  final String date;
  final double revenue;
  final int orders;

  SalesData({
    required this.date,
    required this.revenue,
    required this.orders,
  });
}

class AnalyticsData {
  final double totalRevenue;
  final int totalOrders;
  final int totalUsers;
  final int totalProducts;
  final List<SalesData> weeklySales;
  final List<String> lowStockProducts;

  AnalyticsData({
    required this.totalRevenue,
    required this.totalOrders,
    required this.totalUsers,
    required this.totalProducts,
    required this.weeklySales,
    required this.lowStockProducts,
  });
}
