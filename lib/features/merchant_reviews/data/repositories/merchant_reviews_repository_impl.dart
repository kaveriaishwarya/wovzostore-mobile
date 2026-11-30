import '../../data/datasources/merchant_reviews_remote_datasource.dart';
import '../../data/models/review_model.dart';
import '../../domain/repositories/merchant_reviews_repository.dart';

class MerchantReviewsRepositoryImpl implements MerchantReviewsRepository {
  final MerchantReviewsRemoteDataSource _remoteDataSource;

  MerchantReviewsRepositoryImpl({
    required MerchantReviewsRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<PagedReviewResult> getPendingReviews({
    int page = 1,
    int pageSize = 15,
  }) {
    return _remoteDataSource.getPendingReviews(page: page, pageSize: pageSize);
  }

  @override
  Future<PagedReviewResult> getProductReviews({
    required String productId,
    int page = 1,
    int pageSize = 15,
    ReviewStatus? status,
    int? rating,
  }) {
    return _remoteDataSource.getProductReviews(
      productId: productId,
      page: page,
      pageSize: pageSize,
      status: status,
      rating: rating,
    );
  }

  @override
  Future<ReviewStatisticsModel> getProductReviewStatistics(String productId) {
    return _remoteDataSource.getProductReviewStatistics(productId);
  }

  @override
  Future<ReviewModel> getReviewById(String reviewId) {
    return _remoteDataSource.getReviewById(reviewId);
  }

  @override
  Future<ReviewModel> approveReview(String reviewId) {
    return _remoteDataSource.approveReview(reviewId);
  }

  @override
  Future<ReviewModel> rejectReview(String reviewId, String moderationNotes) {
    return _remoteDataSource.rejectReview(reviewId, moderationNotes);
  }

  @override
  Future<ReviewModel> hideReview(String reviewId, String moderationNotes) {
    return _remoteDataSource.hideReview(reviewId, moderationNotes);
  }

  @override
  Future<List<ReviewProductSummary>> getStoreProducts({int pageSize = 50}) {
    return _remoteDataSource.getStoreProducts(pageSize: pageSize);
  }
}
