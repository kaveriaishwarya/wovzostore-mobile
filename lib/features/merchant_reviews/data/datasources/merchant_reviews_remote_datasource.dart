import 'package:dio/dio.dart';
import '../../../../core/network/api_exception.dart';
import '../models/review_model.dart';

abstract class MerchantReviewsRemoteDataSource {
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

class MerchantReviewsRemoteDataSourceImpl
    implements MerchantReviewsRemoteDataSource {
  final Dio _dio;

  MerchantReviewsRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<PagedReviewResult> getPendingReviews({
    int page = 1,
    int pageSize = 15,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/v1/reviews/pending',
        queryParameters: {'page': page, 'pageSize': pageSize},
      );
      return PagedReviewResult.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<PagedReviewResult> getProductReviews({
    required String productId,
    int page = 1,
    int pageSize = 15,
    ReviewStatus? status,
    int? rating,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/v1/reviews/product/$productId',
        queryParameters: {
          'page': page,
          'pageSize': pageSize,
          if (status != null) 'status': status.value,
          if (rating != null) 'rating': rating,
        },
      );
      return PagedReviewResult.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<ReviewStatisticsModel> getProductReviewStatistics(
      String productId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/v1/reviews/product/$productId/statistics',
      );
      return ReviewStatisticsModel.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<ReviewModel> getReviewById(String reviewId) async {
    try {
      final response =
          await _dio.get<Map<String, dynamic>>('/api/v1/reviews/$reviewId');
      return ReviewModel.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<ReviewModel> approveReview(String reviewId) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/reviews/$reviewId/approve',
      );
      return ReviewModel.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<ReviewModel> rejectReview(
    String reviewId,
    String moderationNotes,
  ) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/reviews/$reviewId/reject',
        data: {'moderationNotes': moderationNotes.trim()},
      );
      return ReviewModel.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<ReviewModel> hideReview(
    String reviewId,
    String moderationNotes,
  ) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/reviews/$reviewId/hide',
        data: {'moderationNotes': moderationNotes.trim()},
      );
      return ReviewModel.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<List<ReviewProductSummary>> getStoreProducts({
    int pageSize = 50,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        '/api/v1/catalog/products',
        queryParameters: {'page': 1, 'pageSize': pageSize, 'includeInactive': true},
      );
      final body = response.data;
      final List<dynamic> items = body is Map<String, dynamic>
          ? ((body['items'] as List<dynamic>?) ??
              (body['data'] as List<dynamic>?) ??
              const [])
          : (body is List<dynamic> ? body : const []);
      return items
          .map((e) => ReviewProductSummary.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
