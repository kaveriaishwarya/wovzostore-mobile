import 'package:dio/dio.dart';
import '../../../../core/network/api_exception.dart';
import '../models/merchant_onboarding_models.dart';

abstract class MerchantOnboardingRemoteDataSource {
  Future<StoreOnboardingStatusModel> getStatus();
  Future<StoreOnboardingStatusModel> updateProgress(
    UpdateOnboardingProgressPayload payload,
  );
  Future<StoreOnboardingStatusModel> completeOnboarding();
  Future<StoreSlugAvailabilityModel> checkSlugAvailability(String slug);
  Future<Map<String, dynamic>> createStore({
    required String name,
    required String slug,
  });
}

class MerchantOnboardingRemoteDataSourceImpl
    implements MerchantOnboardingRemoteDataSource {
  final Dio dio;

  MerchantOnboardingRemoteDataSourceImpl({required this.dio});

  @override
  Future<StoreOnboardingStatusModel> getStatus() async {
    try {
      final response = await dio.get('/api/v1/onboarding');
      return StoreOnboardingStatusModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiUnknownException(message: 'Failed to load onboarding status: $e');
    }
  }

  @override
  Future<StoreOnboardingStatusModel> updateProgress(
    UpdateOnboardingProgressPayload payload,
  ) async {
    try {
      final response = await dio.put(
        '/api/v1/onboarding/progress',
        data: payload.toJson(),
      );
      return StoreOnboardingStatusModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiUnknownException(message: 'Failed to save onboarding progress: $e');
    }
  }

  @override
  Future<StoreOnboardingStatusModel> completeOnboarding() async {
    try {
      final response = await dio.post('/api/v1/onboarding/complete', data: {});
      return StoreOnboardingStatusModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiUnknownException(message: 'Failed to complete onboarding: $e');
    }
  }

  @override
  Future<StoreSlugAvailabilityModel> checkSlugAvailability(String slug) async {
    try {
      final response = await dio.get(
        '/api/v1/stores/check-slug',
        queryParameters: {'slug': slug},
      );
      return StoreSlugAvailabilityModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiUnknownException(message: 'Failed to check slug: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> createStore({
    required String name,
    required String slug,
  }) async {
    try {
      final response = await dio.post(
        '/api/v1/stores',
        data: {'name': name, 'slug': slug},
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiUnknownException(message: 'Failed to create store: $e');
    }
  }
}
