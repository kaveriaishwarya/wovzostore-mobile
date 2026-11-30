import '../../data/models/promotion_model.dart';

abstract class MerchantPromotionsRepository {
  Future<List<PromotionModel>> getPromotions();
  Future<PromotionModel> getPromotionById(String id);
  Future<PromotionModel> getPromotionByCode(String code);
  Future<String> createPromotion(CreatePromotionRequest request);
  Future<void> updatePromotion(String id, UpdatePromotionRequest request);
  Future<void> activatePromotion(String id);
  Future<void> deactivatePromotion(String id);
  Future<void> expirePromotion(String id);
}
