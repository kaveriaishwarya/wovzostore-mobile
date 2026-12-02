import 'package:equatable/equatable.dart';
import '../../../merchant_theme/data/models/store_theme_models.dart';
import '../../data/models/merchant_onboarding_models.dart';

abstract class MerchantOnboardingState extends Equatable {
  const MerchantOnboardingState();

  @override
  List<Object?> get props => [];
}

class MerchantOnboardingInitial extends MerchantOnboardingState {}

class MerchantOnboardingLoading extends MerchantOnboardingState {}

class MerchantOnboardingLoaded extends MerchantOnboardingState {
  final StoreOnboardingStatusModel? status;
  final List<ThemeDefinitionModel> themes;
  final String? selectedThemeId;
  final StoreSlugAvailabilityModel? slugCheck;
  final bool isSaving;
  final String? message;
  final String? error;

  const MerchantOnboardingLoaded({
    required this.status,
    required this.themes,
    this.selectedThemeId,
    this.slugCheck,
    this.isSaving = false,
    this.message,
    this.error,
  });

  MerchantOnboardingLoaded copyWith({
    StoreOnboardingStatusModel? status,
    List<ThemeDefinitionModel>? themes,
    String? selectedThemeId,
    StoreSlugAvailabilityModel? slugCheck,
    bool? isSaving,
    String? message,
    String? error,
    bool clearFeedback = false,
  }) {
    return MerchantOnboardingLoaded(
      status: status ?? this.status,
      themes: themes ?? this.themes,
      selectedThemeId: selectedThemeId ?? this.selectedThemeId,
      slugCheck: slugCheck ?? this.slugCheck,
      isSaving: isSaving ?? this.isSaving,
      message: clearFeedback ? null : (message ?? this.message),
      error: clearFeedback ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [
        status,
        themes,
        selectedThemeId,
        slugCheck,
        isSaving,
        message,
        error,
      ];
}

class MerchantOnboardingError extends MerchantOnboardingState {
  final String message;

  const MerchantOnboardingError(this.message);

  @override
  List<Object?> get props => [message];
}
