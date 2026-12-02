import '../../data/models/merchant_onboarding_models.dart';

abstract class MerchantOnboardingRepository {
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
