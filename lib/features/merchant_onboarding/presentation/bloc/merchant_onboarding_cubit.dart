import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../merchant_theme/data/models/store_theme_models.dart';
import '../../../merchant_theme/domain/repositories/merchant_theme_repository.dart';
import '../../data/models/merchant_onboarding_models.dart';
import '../../domain/repositories/merchant_onboarding_repository.dart';
import 'merchant_onboarding_state.dart';

class MerchantOnboardingCubit extends Cubit<MerchantOnboardingState> {
  final MerchantOnboardingRepository repository;
  final MerchantThemeRepository themeRepository;

  MerchantOnboardingCubit({
    required this.repository,
    required this.themeRepository,
  }) : super(MerchantOnboardingInitial());

  Future<void> load({bool hasActiveStore = true}) async {
    emit(MerchantOnboardingLoading());
    try {
      final themes = await themeRepository.getThemesCatalog();
      if (!hasActiveStore) {
        emit(MerchantOnboardingLoaded(
          status: null,
          themes: themes,
          selectedThemeId: themes.isNotEmpty ? themes.first.themeId : 'fashion',
        ));
        return;
      }

      final status = await repository.getStatus();
      StoreThemeStateModel? themeState;
      try {
        themeState = await themeRepository.getStoreTheme();
      } catch (_) {}

      emit(MerchantOnboardingLoaded(
        status: status,
        themes: themes,
        selectedThemeId: themeState?.selectedThemeId ??
            (themes.isNotEmpty ? themes.first.themeId : 'fashion'),
      ));
    } catch (e) {
      emit(MerchantOnboardingError(e.toString()));
    }
  }

  Future<void> checkSlug(String slug) async {
    final current = state;
    if (current is! MerchantOnboardingLoaded) return;
    try {
      final result = await repository.checkSlugAvailability(slug);
      emit(current.copyWith(slugCheck: result, clearFeedback: true));
    } catch (e) {
      emit(current.copyWith(error: e.toString()));
    }
  }

  Future<bool> createStore({
    required String name,
    required String slug,
  }) async {
    final current = state;
    if (current is! MerchantOnboardingLoaded) return false;
    emit(current.copyWith(isSaving: true, clearFeedback: true));
    try {
      await repository.createStore(name: name, slug: slug);
      final status = await repository.getStatus();
      emit(current.copyWith(
        status: status,
        isSaving: false,
        message: 'Store "$name" created successfully!',
      ));
      return true;
    } catch (e) {
      emit(current.copyWith(isSaving: false, error: e.toString()));
      return false;
    }
  }

  Future<void> saveBusinessInfo({
    required String businessCategory,
    required String businessDescription,
  }) async {
    final current = state;
    if (current is! MerchantOnboardingLoaded || current.status == null) return;
    emit(current.copyWith(isSaving: true, clearFeedback: true));
    try {
      final s = current.status!;
      final updated = await repository.updateProgress(
        UpdateOnboardingProgressPayload(
          currentStep: s.currentStep < 4 ? 4 : s.currentStep,
          completedSteps: {...s.completedSteps, 1, 2, 3}.toList()..sort(),
          skippedSteps: s.skippedSteps,
          businessCategory: businessCategory,
          businessDescription: businessDescription,
          seoTitle: s.seoTitle,
          seoDescription: s.seoDescription,
          previewCompleted: s.previewCompleted,
        ),
      );
      emit(current.copyWith(
        status: updated,
        isSaving: false,
        message: 'Business details saved.',
      ));
    } catch (e) {
      emit(current.copyWith(isSaving: false, error: e.toString()));
    }
  }

  Future<void> selectTheme(ThemeDefinitionModel theme) async {
    final current = state;
    if (current is! MerchantOnboardingLoaded || current.status == null) return;
    emit(current.copyWith(isSaving: true, clearFeedback: true));
    try {
      await themeRepository.saveDraft(theme.themeId, theme.defaultConfiguration);
      final updated = await repository.getStatus();
      emit(current.copyWith(
        status: updated,
        selectedThemeId: theme.themeId,
        isSaving: false,
        message: '${theme.name} theme saved as draft.',
      ));
    } catch (e) {
      emit(current.copyWith(isSaving: false, error: e.toString()));
    }
  }

  Future<void> publishAndComplete() async {
    final current = state;
    if (current is! MerchantOnboardingLoaded || current.status == null) return;
    emit(current.copyWith(isSaving: true, clearFeedback: true));
    try {
      await themeRepository.publishTheme();
      final updated = await repository.completeOnboarding();
      emit(current.copyWith(
        status: updated,
        isSaving: false,
        message: 'Storefront published and onboarding completed!',
      ));
    } catch (e) {
      emit(current.copyWith(isSaving: false, error: e.toString()));
    }
  }
}
