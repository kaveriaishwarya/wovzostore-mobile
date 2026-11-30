import '../../data/models/merchant_banner_model.dart';

abstract class MerchantBannersRepository {
  Future<List<MerchantBannerModel>> getBanners({bool includeInactive = true});
  Future<MerchantBannerModel> getBannerById(String id);
  Future<MerchantBannerModel> createBanner(CreateBannerRequest request);
  Future<MerchantBannerModel> updateBanner(String id, UpdateBannerRequest request);
  Future<void> activateBanner(String id);
  Future<void> deactivateBanner(String id);
  Future<void> deleteBanner(String id);
  Future<String> uploadBannerImage(String filePath, {String? fileName});
}
