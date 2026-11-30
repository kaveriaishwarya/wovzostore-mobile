import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/models/merchant_banner_model.dart';
import '../../domain/repositories/merchant_banners_repository.dart';
import 'merchant_banners_state.dart';

class MerchantBannersCubit extends Cubit<MerchantBannersState> {
  final MerchantBannersRepository _repository;

  MerchantBannersCubit({
    required MerchantBannersRepository repository,
  })  : _repository = repository,
        super(const MerchantBannersState());

  Future<void> syncContext({String? userId, String? storeId}) async {
    if (userId == null ||
        userId.isEmpty ||
        storeId == null ||
        storeId.isEmpty) {
      clear();
      return;
    }

    final changed =
        state.activeUserId != userId || state.activeStoreId != storeId;
    if (changed) {
      final wasLoaded =
          state.loadStatus == MerchantBannersLoadStatus.loaded;
      emit(MerchantBannersState(
        activeUserId: userId,
        activeStoreId: storeId,
      ));
      if (wasLoaded) {
        await loadBanners();
      }
    }
  }

  Future<void> loadBanners() async {
    emit(state.copyWith(
      loadStatus: MerchantBannersLoadStatus.loading,
      clearError: true,
    ));

    try {
      final items = await _repository.getBanners(includeInactive: true);
      emit(state.copyWith(
        loadStatus: MerchantBannersLoadStatus.loaded,
        banners: items,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        loadStatus: MerchantBannersLoadStatus.error,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        loadStatus: MerchantBannersLoadStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void setSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  void setStatusFilter(bool? isActive) {
    emit(state.copyWith(
      statusFilter: isActive,
      clearStatusFilter: isActive == null,
    ));
  }

  void setLinkTypeFilter(BannerLinkType? type) {
    emit(state.copyWith(
      linkTypeFilter: type,
      clearLinkTypeFilter: type == null,
    ));
  }

  void clear() {
    emit(const MerchantBannersState());
  }
}
