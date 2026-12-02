import '../../domain/repositories/merchant_theme_repository.dart';
import '../datasources/merchant_theme_remote_datasource.dart';
import '../models/store_theme_models.dart';

class MerchantThemeRepositoryImpl implements MerchantThemeRepository {
  final MerchantThemeRemoteDataSource remoteDataSource;

  MerchantThemeRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<ThemeDefinitionModel>> getThemesCatalog() =>
      remoteDataSource.getThemesCatalog();

  @override
  Future<StoreThemeStateModel> getStoreTheme() =>
      remoteDataSource.getStoreTheme();

  @override
  Future<StoreThemeStateModel> saveDraft(
    String selectedThemeId,
    ThemeConfigurationModel draftConfiguration,
  ) =>
      remoteDataSource.saveDraft(selectedThemeId, draftConfiguration);

  @override
  Future<PreviewStoreThemeResponseModel> previewTheme(
    String themeId,
    ThemeConfigurationModel configuration,
  ) =>
      remoteDataSource.previewTheme(themeId, configuration);

  @override
  Future<StoreThemeStateModel> publishTheme() =>
      remoteDataSource.publishTheme();

  @override
  Future<StoreThemeStateModel> revertTheme() =>
      remoteDataSource.revertTheme();
}
