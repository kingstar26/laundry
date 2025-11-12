import '../models/review_model.dart';

/// Simple in-memory singleton review service so all parts of the app
/// share the same review list when `ReviewService()` is called.
class ReviewService {
  // Singleton boilerplate
  static final ReviewService _instance = ReviewService._internal();
  factory ReviewService() => _instance;
  ReviewService._internal();

  static final List<ReviewModel> _sharedReviews = [];

  Future<String> createReview({
    required String orderId,
    required String userId,
    required String userName,
    required int rating,
    required String comment,
  }) async {
    final review = ReviewModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      orderId: orderId,
      userId: userId,
      userName: userName,
      rating: rating,
      comment: comment,
      createdAt: DateTime.now(),
    );

    _sharedReviews.add(review);
    return review.id;
  }

  Future<List<ReviewModel>> getAllReviews() async {
    return List<ReviewModel>.from(_sharedReviews);
  }

  Future<List<ReviewModel>> getReviewsForOrder(String orderId) async {
    return _sharedReviews.where((review) => review.orderId == orderId).toList();
  }

  Future<void> addReview(ReviewModel review) async {
    _sharedReviews.add(review);
  }

  Future<double> getAverageRating() async {
    if (_sharedReviews.isEmpty) return 0.0;
    final totalRating = _sharedReviews.fold<int>(
      0,
      (sum, review) => sum + review.rating,
    );
    return totalRating / _sharedReviews.length;
  }
}


