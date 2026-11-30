import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/models/review_model.dart';
import '../../domain/repositories/merchant_reviews_repository.dart';
import 'merchant_reviews_state.dart';

class MerchantReviewsCubit extends Cubit<MerchantReviewsState> {
  final MerchantReviewsRepository _repository;
  static const int _pageSize = 15;

  MerchantReviewsCubit({
    required MerchantReviewsRepository repository,
  })  : _repository = repository,
        super(const MerchantReviewsState());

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
          state.loadStatus == MerchantReviewsLoadStatus.loaded;
      emit(MerchantReviewsState(
        activeUserId: userId,
        activeStoreId: storeId,
      ));
      if (wasLoaded) {
        await loadReviews();
      }
    }
  }

  Future<void> loadReviews({bool refreshProducts = true}) async {
    emit(state.copyWith(
      loadStatus: MerchantReviewsLoadStatus.loading,
      currentPage: 1,
      clearError: true,
    ));

    try {
      var products = state.products;
      if (refreshProducts || products.isEmpty) {
        try {
          products = await _repository.getStoreProducts(pageSize: 50);
        } catch (_) {
          // Non-fatal if products list fails; reviews still load
        }
      }

      if (state.activeTab == ReviewsListTab.pendingQueue) {
        final result = await _repository.getPendingReviews(
          page: 1,
          pageSize: _pageSize,
        );
        emit(state.copyWith(
          loadStatus: MerchantReviewsLoadStatus.loaded,
          products: products,
          reviews: result.data,
          currentPage: result.page,
          hasNextPage: result.hasNextPage,
          clearStatistics: true,
        ));
      } else {
        final productId = state.selectedProductId ??
            (products.isNotEmpty ? products.first.id : null);
        if (productId == null) {
          emit(state.copyWith(
            loadStatus: MerchantReviewsLoadStatus.loaded,
            products: products,
            reviews: const [],
            hasNextPage: false,
            clearStatistics: true,
          ));
          return;
        }

        final result = await _repository.getProductReviews(
          productId: productId,
          page: 1,
          pageSize: _pageSize,
          status: state.statusFilter,
          rating: state.ratingFilter,
        );

        ReviewStatisticsModel? stats;
        try {
          stats = await _repository.getProductReviewStatistics(productId);
        } catch (_) {}

        emit(state.copyWith(
          loadStatus: MerchantReviewsLoadStatus.loaded,
          products: products,
          selectedProductId: productId,
          reviews: result.data,
          statistics: stats,
          currentPage: result.page,
          hasNextPage: result.hasNextPage,
        ));
      }
    } on ApiException catch (e) {
      emit(state.copyWith(
        loadStatus: MerchantReviewsLoadStatus.error,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        loadStatus: MerchantReviewsLoadStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> loadMore() async {
    if (!state.hasNextPage || state.isLoadingMore || state.isLoading) return;

    emit(state.copyWith(loadStatus: MerchantReviewsLoadStatus.loadingMore));
    try {
      final nextPage = state.currentPage + 1;
      final PagedReviewResult result;
      if (state.activeTab == ReviewsListTab.pendingQueue) {
        result = await _repository.getPendingReviews(
          page: nextPage,
          pageSize: _pageSize,
        );
      } else {
        final productId = state.selectedProductId;
        if (productId == null) return;
        result = await _repository.getProductReviews(
          productId: productId,
          page: nextPage,
          pageSize: _pageSize,
          status: state.statusFilter,
          rating: state.ratingFilter,
        );
      }

      emit(state.copyWith(
        loadStatus: MerchantReviewsLoadStatus.loaded,
        reviews: [...state.reviews, ...result.data],
        currentPage: result.page,
        hasNextPage: result.hasNextPage,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        loadStatus: MerchantReviewsLoadStatus.loaded,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        loadStatus: MerchantReviewsLoadStatus.loaded,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> switchTab(ReviewsListTab tab) async {
    if (state.activeTab == tab) return;
    emit(state.copyWith(
      activeTab: tab,
      clearStatusFilter: true,
      clearRatingFilter: true,
      clearStatistics: true,
    ));
    await loadReviews(refreshProducts: false);
  }

  Future<void> selectProduct(String productId) async {
    if (state.selectedProductId == productId) return;
    emit(state.copyWith(selectedProductId: productId));
    await loadReviews(refreshProducts: false);
  }

  Future<void> setStatusFilter(ReviewStatus? status) async {
    emit(state.copyWith(
      statusFilter: status,
      clearStatusFilter: status == null,
    ));
    if (state.activeTab == ReviewsListTab.byProduct) {
      await loadReviews(refreshProducts: false);
    }
  }

  Future<void> setRatingFilter(int? rating) async {
    emit(state.copyWith(
      ratingFilter: rating,
      clearRatingFilter: rating == null,
    ));
    if (state.activeTab == ReviewsListTab.byProduct) {
      await loadReviews(refreshProducts: false);
    }
  }

  void setSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  void clear() {
    emit(const MerchantReviewsState());
  }
}
