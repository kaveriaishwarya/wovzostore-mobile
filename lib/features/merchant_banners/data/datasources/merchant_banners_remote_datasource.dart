import 'package:dio/dio.dart';
import '../../../../core/network/api_exception.dart';
import '../models/merchant_banner_model.dart';

abstract class MerchantBannersRemoteDataSource {
  Future<List<MerchantBannerModel>> getBanners({bool includeInactive = true});
  Future<MerchantBannerModel> getBannerById(String id);
  Future<MerchantBannerModel> createBanner(CreateBannerRequest request);
  Future<MerchantBannerModel> updateBanner(String id, UpdateBannerRequest request);
  Future<void> activateBanner(String id);
  Future<void> deactivateBanner(String id);
  Future<void> deleteBanner(String id);
  Future<String> uploadBannerImage(String filePath, {String? fileName});
}

class MerchantBannersRemoteDataSourceImpl
    implements MerchantBannersRemoteDataSource {
  final Dio _dio;

  static const int maxImageBytes = 5 * 1024 * 1024;
  static const List<String> allowedExtensions = [
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
  ];

  MerchantBannersRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  static String? validateImageFile(String fileName, int fileSizeBytes) {
    final lower = fileName.toLowerCase();
    final validExt = allowedExtensions.any((ext) => lower.endsWith(ext));
    if (!validExt) {
      return 'Unsupported image format. Use JPG, PNG, or WEBP.';
    }
    if (fileSizeBytes <= 0) {
      return 'Selected image file is empty.';
    }
    if (fileSizeBytes > maxImageBytes) {
      return 'Banner image must not exceed 5 MB.';
    }
    return null;
  }

  @override
  Future<List<MerchantBannerModel>> getBanners({
    bool includeInactive = true,
  }) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/api/v1/catalog/banners',
        queryParameters: {'includeInactive': includeInactive},
      );
      final data = response.data ?? const [];
      return data
          .map((e) => MerchantBannerModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<MerchantBannerModel> getBannerById(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/v1/catalog/banners/$id',
      );
      return MerchantBannerModel.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<MerchantBannerModel> createBanner(CreateBannerRequest request) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/catalog/banners',
        data: request.toJson(),
      );
      return MerchantBannerModel.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<MerchantBannerModel> updateBanner(
    String id,
    UpdateBannerRequest request,
  ) async {
    try {
      final response = await _dio.put<Map<String, dynamic>>(
        '/api/v1/catalog/banners/$id',
        data: request.toJson(),
      );
      return MerchantBannerModel.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> activateBanner(String id) async {
    try {
      await _dio.post<void>('/api/v1/catalog/banners/$id/activate');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> deactivateBanner(String id) async {
    try {
      await _dio.post<void>('/api/v1/catalog/banners/$id/deactivate');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> deleteBanner(String id) async {
    try {
      await _dio.delete<void>('/api/v1/catalog/banners/$id');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<String> uploadBannerImage(String filePath, {String? fileName}) async {
    try {
      final resolvedName = fileName ?? filePath.split(RegExp(r'[/\\]')).last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          filePath,
          filename: resolvedName,
        ),
      });
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/catalog/banners/upload-image',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return response.data?['imageUrl']?.toString() ?? '';
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
