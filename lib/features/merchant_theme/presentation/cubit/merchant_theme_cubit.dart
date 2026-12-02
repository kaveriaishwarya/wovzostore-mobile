import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/store_theme_models.dart';
import '../../domain/repositories/merchant_theme_repository.dart';
import 'merchant_theme_state.dart';

class MerchantThemeCubit extends Cubit<MerchantThemeState> {
  final MerchantThemeRepository repository;

  MerchantThemeCubit({required this.repository})
      : super(const MerchantThemeState());

  Future<void> loadThemeWorkspace() async {
    emit(state.copyWith(
      status: MerchantThemeStatus.loading,
      clearError: true,
      clearFeedback: true,
    ));
    try {
      final results = await Future.wait([
        repository.getThemesCatalog(),
        repository.getStoreTheme(),
      ]);
      final themes = results[0] as List<ThemeDefinitionModel>;
      final themeState = results[1] as StoreThemeStateModel;
      emit(state.copyWith(
        status: MerchantThemeStatus.loaded,
        themes: themes,
        themeState: themeState,
        editingDraft: themeState.draftConfiguration,
        hasLocalEdits: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantThemeStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void selectTheme(ThemeDefinitionModel theme) {
    final current = state.editingDraft;
    final next = theme.defaultConfiguration.copyWith(
      storeDisplayName: current?.storeDisplayName,
      logoUrl: current?.logoUrl,
      faviconUrl: current?.faviconUrl,
    );
    emit(state.copyWith(
      editingDraft: next,
      hasLocalEdits: true,
      clearFeedback: true,
      clearError: true,
    ));
  }

  void updateCustomization({
    String? storeDisplayName,
    String? logoUrl,
    String? primaryColor,
    String? accentColor,
    String? backgroundColor,
  }) {
    final current = state.editingDraft;
    if (current == null) return;
    emit(state.copyWith(
      editingDraft: current.copyWith(
        storeDisplayName: storeDisplayName,
        logoUrl: logoUrl,
        primaryColor: primaryColor,
        accentColor: accentColor,
        backgroundColor: backgroundColor,
      ),
      hasLocalEdits: true,
      clearFeedback: true,
      clearError: true,
    ));
  }

  Future<void> saveDraft() async {
    final draft = state.editingDraft;
    if (draft == null) return;
    emit(state.copyWith(
      status: MerchantThemeStatus.saving,
      clearError: true,
      clearFeedback: true,
    ));
    try {
      final updated = await repository.saveDraft(draft.themeId, draft);
      emit(state.copyWith(
        status: MerchantThemeStatus.loaded,
        themeState: updated,
        editingDraft: updated.draftConfiguration,
        hasLocalEdits: false,
        feedbackMessage: 'Draft saved. Live storefront is unchanged until published.',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantThemeStatus.loaded,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> previewTheme() async {
    final draft = state.editingDraft;
    if (draft == null) return;
    emit(state.copyWith(
      status: MerchantThemeStatus.saving,
      clearError: true,
      clearFeedback: true,
    ));
    try {
      final preview = await repository.previewTheme(draft.themeId, draft);
      emit(state.copyWith(
        status: MerchantThemeStatus.loaded,
        editingDraft: preview.previewConfiguration,
        feedbackMessage: 'Preview validated for ${preview.themeId}.',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantThemeStatus.loaded,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> publishTheme() async {
    final draft = state.editingDraft;
    if (draft == null) return;
    emit(state.copyWith(
      status: MerchantThemeStatus.saving,
      clearError: true,
      clearFeedback: true,
    ));
    try {
      if (state.hasLocalEdits) {
        await repository.saveDraft(draft.themeId, draft);
      }
      final published = await repository.publishTheme();
      emit(state.copyWith(
        status: MerchantThemeStatus.loaded,
        themeState: published,
        editingDraft: published.draftConfiguration,
        hasLocalEdits: false,
        feedbackMessage: 'Theme "${published.selectedThemeId}" published to live storefront.',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantThemeStatus.loaded,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> revertTheme() async {
    emit(state.copyWith(
      status: MerchantThemeStatus.saving,
      clearError: true,
      clearFeedback: true,
    ));
    try {
      final reverted = await repository.revertTheme();
      emit(state.copyWith(
        status: MerchantThemeStatus.loaded,
        themeState: reverted,
        editingDraft: reverted.draftConfiguration,
        hasLocalEdits: false,
        feedbackMessage: 'Reverted to safe previous/default theme.',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantThemeStatus.loaded,
        errorMessage: e.toString(),
      ));
    }
  }
}
