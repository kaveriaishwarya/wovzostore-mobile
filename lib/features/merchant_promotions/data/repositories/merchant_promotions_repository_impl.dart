import '../../data/datasources/merchant_promotions_remote_datasource.dart';
import '../../data/models/promotion_model.dart';
import '../../domain/repositories/merchant_promotions_repository.dart';

class MerchantPromotionsRepositoryImpl implements MerchantPromotionsRepository {
  final MerchantPromotionsRemoteDataSource _remoteDataSource;

  MerchantPromotionsRepositoryImpl({
    required MerchantPromotionsRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<List<PromotionModel>> getPromotions() {
    // /api/v1/promotions/applicable returns full PromotionDto objects
    // (including description, usageLimit, usageCount, minOrder, maxDiscount)
    // ordered by Priority descending.
    return _remoteDataSource.getApplicablePromotions();
  }

  @override
  Future<PromotionModel> getPromotionById(String id) {
    return _remoteDataSource.getPromotionById(id);
  }

  @override
  Future<PromotionModel> getPromotionByCode(String code) {
    return _remoteDataSource.getPromotionByCode(code);
  }

  @override
  Future<String> createPromotion(CreatePromotionRequest request) {
    return _remoteDataSource.createPromotion(request);
  }

  @override
  Future<void> updatePromotion(String id, UpdatePromotionRequest request) {
    return _remoteDataSource.updatePromotion(id, request);
  }

  @override
  Future<void> activatePromotion(String id) {
    return _remoteDataSource.activatePromotion(id);
  }

  @override
  Future<void> deactivatePromotion(String id) {
    return _remoteDataSource.deactivatePromotion(id);
  }

  @override
  Future<void> expirePromotion(String id) {
    return _remoteDataSource.expirePromotion(id);
  }
}
