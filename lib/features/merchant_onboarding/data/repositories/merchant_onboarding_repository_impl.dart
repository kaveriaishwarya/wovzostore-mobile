import '../../domain/repositories/merchant_onboarding_repository.dart';
import '../datasources/merchant_onboarding_remote_datasource.dart';
import '../models/merchant_onboarding_models.dart';

class MerchantOnboardingRepositoryImpl implements MerchantOnboardingRepository {
  final MerchantOnboardingRemoteDataSource remoteDataSource;

  MerchantOnboardingRepositoryImpl({required this.remoteDataSource});

  @override
  Future<StoreOnboardingStatusModel> getStatus() => remoteDataSource.getStatus();

  @override
  Future<StoreOnboardingStatusModel> updateProgress(
    UpdateOnboardingProgressPayload payload,
  ) =>
      remoteDataSource.updateProgress(payload);

  @override
  Future<StoreOnboardingStatusModel> completeOnboarding() =>
      remoteDataSource.completeOnboarding();

  @override
  Future<StoreSlugAvailabilityModel> checkSlugAvailability(String slug) =>
      remoteDataSource.checkSlugAvailability(slug);

  @override
  Future<Map<String, dynamic>> createStore({
    required String name,
    required String slug,
  }) =>
      remoteDataSource.createStore(name: name, slug: slug);
}
