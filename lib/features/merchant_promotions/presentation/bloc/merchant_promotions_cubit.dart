import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/models/promotion_model.dart';
import '../../domain/repositories/merchant_promotions_repository.dart';
import 'merchant_promotions_state.dart';

class MerchantPromotionsCubit extends Cubit<MerchantPromotionsState> {
  final MerchantPromotionsRepository _repository;

  MerchantPromotionsCubit({
    required MerchantPromotionsRepository repository,
  })  : _repository = repository,
        super(const MerchantPromotionsState());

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
      final wasLoaded = state.status == MerchantPromotionsStatus.loaded;
      emit(MerchantPromotionsState(
        activeUserId: userId,
        activeStoreId: storeId,
      ));
      if (wasLoaded) {
        await loadPromotions();
      }
    }
  }

  Future<void> loadPromotions() async {
    emit(state.copyWith(
      status: MerchantPromotionsStatus.loading,
      visibleCount: MerchantPromotionsState.pageSize,
      clearError: true,
      clearLookupError: true,
    ));

    try {
      final items = await _repository.getPromotions();
      emit(state.copyWith(
        status: MerchantPromotionsStatus.loaded,
        promotions: items,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantPromotionsStatus.error,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantPromotionsStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void setSearchQuery(String query) {
    emit(state.copyWith(
      searchQuery: query,
      visibleCount: MerchantPromotionsState.pageSize,
    ));
  }

  void setPromotionTypeFilter(PromotionType? type) {
    emit(state.copyWith(
      promotionTypeFilter: type,
      clearPromotionTypeFilter: type == null,
      visibleCount: MerchantPromotionsState.pageSize,
    ));
  }

  void setDiscountTypeFilter(DiscountType? type) {
    emit(state.copyWith(
      discountTypeFilter: type,
      clearDiscountTypeFilter: type == null,
      visibleCount: MerchantPromotionsState.pageSize,
    ));
  }

  void setStatusFilter(PromotionStatus? status) {
    emit(state.copyWith(
      statusFilter: status,
      clearStatusFilter: status == null,
      visibleCount: MerchantPromotionsState.pageSize,
    ));
  }

  void loadMore() {
    if (!state.hasMore) return;
    emit(state.copyWith(
      visibleCount: state.visibleCount + MerchantPromotionsState.pageSize,
    ));
  }

  Future<PromotionModel?> lookupByCode(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) {
      emit(state.copyWith(lookupError: 'Please enter a promotion code.'));
      return null;
    }

    emit(state.copyWith(isLookingUp: true, clearLookupError: true));
    try {
      final promo = await _repository.getPromotionByCode(normalized);
      emit(state.copyWith(isLookingUp: false));
      return promo;
    } on ApiNotFoundException {
      emit(state.copyWith(
        isLookingUp: false,
        lookupError: 'Code "$normalized" was not found in this store.',
      ));
      return null;
    } on ApiException catch (e) {
      emit(state.copyWith(
        isLookingUp: false,
        lookupError: e.message,
      ));
      return null;
    } catch (e) {
      emit(state.copyWith(
        isLookingUp: false,
        lookupError: e.toString(),
      ));
      return null;
    }
  }

  void clearLookupError() {
    if (state.lookupError != null) {
      emit(state.copyWith(clearLookupError: true));
    }
  }

  void clear() {
    emit(const MerchantPromotionsState());
  }
}
