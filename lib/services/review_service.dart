import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/review.dart';

class ReviewService {
  static const String _reviewsKey = 'reviews';

  Future<List<Review>> getReviewsForProduct(String productId) async {
    final prefs = await SharedPreferences.getInstance();
    final reviewsJson = prefs.getStringList(_reviewsKey) ?? [];
    final allReviews = reviewsJson.map((json) => Review.fromJson(jsonDecode(json))).toList();
    return allReviews.where((review) => review.productId == productId).toList();
  }

  Future<void> addReview(Review review) async {
    final prefs = await SharedPreferences.getInstance();
    final reviewsJson = prefs.getStringList(_reviewsKey) ?? [];
    reviewsJson.add(jsonEncode(review.toJson()));
    await prefs.setStringList(_reviewsKey, reviewsJson);
  }

  Future<double> getAverageRating(String productId) async {
    final reviews = await getReviewsForProduct(productId);
    if (reviews.isEmpty) return 0.0;
    final totalRating = reviews.fold(0.0, (sum, review) => sum + review.rating);
    return totalRating / reviews.length;
  }

  Future<int> getReviewCount(String productId) async {
    final reviews = await getReviewsForProduct(productId);
    return reviews.length;
  }

  Future<bool> hasUserReviewed(String productId, String userId) async {
    final reviews = await getReviewsForProduct(productId);
    return reviews.any((review) => review.userId == userId);
  }
}
