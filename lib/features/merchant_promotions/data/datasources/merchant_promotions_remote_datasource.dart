import 'package:dio/dio.dart';
import '../../../../core/network/api_exception.dart';
import '../models/promotion_model.dart';

abstract class MerchantPromotionsRemoteDataSource {
  Future<List<PromotionModel>> getActivePromotions();
  Future<List<PromotionModel>> getApplicablePromotions();
  Future<PromotionModel> getPromotionById(String id);
  Future<PromotionModel> getPromotionByCode(String code);
  Future<String> createPromotion(CreatePromotionRequest request);
  Future<void> updatePromotion(String id, UpdatePromotionRequest request);
  Future<void> activatePromotion(String id);
  Future<void> deactivatePromotion(String id);
  Future<void> expirePromotion(String id);
}

class MerchantPromotionsRemoteDataSourceImpl
    implements MerchantPromotionsRemoteDataSource {
  final Dio _dio;

  MerchantPromotionsRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<List<PromotionModel>> getActivePromotions() async {
    try {
      final response = await _dio.get<List<dynamic>>('/api/v1/promotions/active');
      final data = response.data ?? const [];
      return data
          .map((e) => PromotionModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<List<PromotionModel>> getApplicablePromotions() async {
    try {
      final response =
          await _dio.get<List<dynamic>>('/api/v1/promotions/applicable');
      final data = response.data ?? const [];
      return data
          .map((e) => PromotionModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<PromotionModel> getPromotionById(String id) async {
    try {
      final response =
          await _dio.get<Map<String, dynamic>>('/api/v1/promotions/$id');
      return PromotionModel.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<PromotionModel> getPromotionByCode(String code) async {
    try {
      final normalized = Uri.encodeComponent(code.trim().toUpperCase());
      final response = await _dio
          .get<Map<String, dynamic>>('/api/v1/promotions/code/$normalized');
      return PromotionModel.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<String> createPromotion(CreatePromotionRequest request) async {
    try {
      final response = await _dio.post<dynamic>(
        '/api/v1/promotions',
        data: request.toJson(),
      );
      final raw = response.data?.toString() ?? '';
      return raw.replaceAll('"', '').trim();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> updatePromotion(
      String id, UpdatePromotionRequest request) async {
    try {
      await _dio.put<void>(
        '/api/v1/promotions/$id',
        data: request.toJson(),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> activatePromotion(String id) async {
    try {
      await _dio.post<void>('/api/v1/promotions/$id/activate');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> deactivatePromotion(String id) async {
    try {
      await _dio.post<void>('/api/v1/promotions/$id/deactivate');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> expirePromotion(String id) async {
    try {
      await _dio.post<void>('/api/v1/promotions/$id/expire');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
