import '../../data/models/review_model.dart';

abstract class MerchantReviewsRepository {
  Future<PagedReviewResult> getPendingReviews({int page = 1, int pageSize = 15});
  Future<PagedReviewResult> getProductReviews({
    required String productId,
    int page = 1,
    int pageSize = 15,
    ReviewStatus? status,
    int? rating,
  });
  Future<ReviewStatisticsModel> getProductReviewStatistics(String productId);
  Future<ReviewModel> getReviewById(String reviewId);
  Future<ReviewModel> approveReview(String reviewId);
  Future<ReviewModel> rejectReview(String reviewId, String moderationNotes);
  Future<ReviewModel> hideReview(String reviewId, String moderationNotes);
  Future<List<ReviewProductSummary>> getStoreProducts({int pageSize = 50});
}
