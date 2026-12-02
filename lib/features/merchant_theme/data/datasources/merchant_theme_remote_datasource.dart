import 'package:dio/dio.dart';
import '../../../../core/network/api_exception.dart';
import '../models/store_theme_models.dart';

abstract class MerchantThemeRemoteDataSource {
  Future<List<ThemeDefinitionModel>> getThemesCatalog();
  Future<StoreThemeStateModel> getStoreTheme();
  Future<StoreThemeStateModel> saveDraft(
    String selectedThemeId,
    ThemeConfigurationModel draftConfiguration,
  );
  Future<PreviewStoreThemeResponseModel> previewTheme(
    String themeId,
    ThemeConfigurationModel configuration,
  );
  Future<StoreThemeStateModel> publishTheme();
  Future<StoreThemeStateModel> revertTheme();
}

class MerchantThemeRemoteDataSourceImpl implements MerchantThemeRemoteDataSource {
  final Dio dio;

  MerchantThemeRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<ThemeDefinitionModel>> getThemesCatalog() async {
    try {
      final response = await dio.get('/api/v1/store-theme/themes');
      final list = response.data as List<dynamic>;
      return list
          .map((e) => ThemeDefinitionModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiUnknownException(message: 'Failed to load themes: $e');
    }
  }

  @override
  Future<StoreThemeStateModel> getStoreTheme() async {
    try {
      final response = await dio.get('/api/v1/store-theme');
      return StoreThemeStateModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiUnknownException(message: 'Failed to load store theme: $e');
    }
  }

  @override
  Future<StoreThemeStateModel> saveDraft(
    String selectedThemeId,
    ThemeConfigurationModel draftConfiguration,
  ) async {
    try {
      final response = await dio.put(
        '/api/v1/store-theme/draft',
        data: {
          'selectedThemeId': selectedThemeId,
          'draftConfiguration': draftConfiguration.toJson(),
        },
      );
      return StoreThemeStateModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiUnknownException(message: 'Failed to save theme draft: $e');
    }
  }

  @override
  Future<PreviewStoreThemeResponseModel> previewTheme(
    String themeId,
    ThemeConfigurationModel configuration,
  ) async {
    try {
      final response = await dio.post(
        '/api/v1/store-theme/preview',
        data: {
          'themeId': themeId,
          'configuration': configuration.toJson(),
        },
      );
      return PreviewStoreThemeResponseModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiUnknownException(message: 'Failed to preview theme: $e');
    }
  }

  @override
  Future<StoreThemeStateModel> publishTheme() async {
    try {
      final response = await dio.post('/api/v1/store-theme/publish');
      return StoreThemeStateModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiUnknownException(message: 'Failed to publish theme: $e');
    }
  }

  @override
  Future<StoreThemeStateModel> revertTheme() async {
    try {
      final response = await dio.post('/api/v1/store-theme/revert');
      return StoreThemeStateModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiUnknownException(message: 'Failed to revert theme: $e');
    }
  }
}
