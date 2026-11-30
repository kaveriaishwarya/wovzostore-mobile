import '../../data/datasources/merchant_banners_remote_datasource.dart';
import '../../data/models/merchant_banner_model.dart';
import '../../domain/repositories/merchant_banners_repository.dart';

class MerchantBannersRepositoryImpl implements MerchantBannersRepository {
  final MerchantBannersRemoteDataSource _remoteDataSource;

  MerchantBannersRepositoryImpl({
    required MerchantBannersRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<List<MerchantBannerModel>> getBanners({bool includeInactive = true}) {
    return _remoteDataSource.getBanners(includeInactive: includeInactive);
  }

  @override
  Future<MerchantBannerModel> getBannerById(String id) {
    return _remoteDataSource.getBannerById(id);
  }

  @override
  Future<MerchantBannerModel> createBanner(CreateBannerRequest request) {
    return _remoteDataSource.createBanner(request);
  }

  @override
  Future<MerchantBannerModel> updateBanner(
    String id,
    UpdateBannerRequest request,
  ) {
    return _remoteDataSource.updateBanner(id, request);
  }

  @override
  Future<void> activateBanner(String id) {
    return _remoteDataSource.activateBanner(id);
  }

  @override
  Future<void> deactivateBanner(String id) {
    return _remoteDataSource.deactivateBanner(id);
  }

  @override
  Future<void> deleteBanner(String id) {
    return _remoteDataSource.deleteBanner(id);
  }

  @override
  Future<String> uploadBannerImage(String filePath, {String? fileName}) {
    return _remoteDataSource.uploadBannerImage(filePath, fileName: fileName);
  }
}
