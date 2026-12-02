import '../../data/models/store_theme_models.dart';

abstract class MerchantThemeRepository {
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
