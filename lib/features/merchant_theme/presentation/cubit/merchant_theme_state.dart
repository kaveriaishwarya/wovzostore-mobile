import 'package:equatable/equatable.dart';
import '../../data/models/store_theme_models.dart';

enum MerchantThemeStatus {
  initial,
  loading,
  loaded,
  saving,
  error,
}

class MerchantThemeState extends Equatable {
  final MerchantThemeStatus status;
  final List<ThemeDefinitionModel> themes;
  final StoreThemeStateModel? themeState;
  final ThemeConfigurationModel? editingDraft;
  final bool hasLocalEdits;
  final String? feedbackMessage;
  final String? errorMessage;

  const MerchantThemeState({
    this.status = MerchantThemeStatus.initial,
    this.themes = const [],
    this.themeState,
    this.editingDraft,
    this.hasLocalEdits = false,
    this.feedbackMessage,
    this.errorMessage,
  });

  MerchantThemeState copyWith({
    MerchantThemeStatus? status,
    List<ThemeDefinitionModel>? themes,
    StoreThemeStateModel? themeState,
    ThemeConfigurationModel? editingDraft,
    bool? hasLocalEdits,
    String? feedbackMessage,
    bool clearFeedback = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MerchantThemeState(
      status: status ?? this.status,
      themes: themes ?? this.themes,
      themeState: themeState ?? this.themeState,
      editingDraft: editingDraft ?? this.editingDraft,
      hasLocalEdits: hasLocalEdits ?? this.hasLocalEdits,
      feedbackMessage: clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        themes,
        themeState,
        editingDraft,
        hasLocalEdits,
        feedbackMessage,
        errorMessage,
      ];
}
