import 'package:equatable/equatable.dart';
import '../../data/models/review_model.dart';

enum MerchantReviewsLoadStatus { initial, loading, loaded, loadingMore, error }

enum ReviewsListTab { pendingQueue, byProduct }

class MerchantReviewsState extends Equatable {
  final MerchantReviewsLoadStatus loadStatus;
  final ReviewsListTab activeTab;
  final List<ReviewModel> reviews;
  final List<ReviewProductSummary> products;
  final String? selectedProductId;
  final ReviewStatus? statusFilter;
  final int? ratingFilter;
  final String searchQuery;
  final ReviewStatisticsModel? statistics;
  final int currentPage;
  final bool hasNextPage;
  final String? errorMessage;
  final String? activeUserId;
  final String? activeStoreId;

  const MerchantReviewsState({
    this.loadStatus = MerchantReviewsLoadStatus.initial,
    this.activeTab = ReviewsListTab.pendingQueue,
    this.reviews = const [],
    this.products = const [],
    this.selectedProductId,
    this.statusFilter,
    this.ratingFilter,
    this.searchQuery = '',
    this.statistics,
    this.currentPage = 1,
    this.hasNextPage = false,
    this.errorMessage,
    this.activeUserId,
    this.activeStoreId,
  });

  bool get isLoading => loadStatus == MerchantReviewsLoadStatus.loading;
  bool get isLoadingMore => loadStatus == MerchantReviewsLoadStatus.loadingMore;
  bool get isError => loadStatus == MerchantReviewsLoadStatus.error;

  ReviewProductSummary? productFor(String productId) {
    for (final p in products) {
      if (p.id == productId) return p;
    }
    return null;
  }

  List<ReviewModel> get filteredReviews {
    final query = searchQuery.trim().toLowerCase();
    return reviews.where((r) {
      if (activeTab == ReviewsListTab.pendingQueue &&
          ratingFilter != null &&
          r.rating != ratingFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      final productName = (productFor(r.productId)?.name ?? '').toLowerCase();
      return r.title.toLowerCase().contains(query) ||
          r.reviewText.toLowerCase().contains(query) ||
          r.customerDisplayName.toLowerCase().contains(query) ||
          productName.contains(query);
    }).toList();
  }

  MerchantReviewsState copyWith({
    MerchantReviewsLoadStatus? loadStatus,
    ReviewsListTab? activeTab,
    List<ReviewModel>? reviews,
    List<ReviewProductSummary>? products,
    String? selectedProductId,
    bool clearSelectedProductId = false,
    ReviewStatus? statusFilter,
    bool clearStatusFilter = false,
    int? ratingFilter,
    bool clearRatingFilter = false,
    String? searchQuery,
    ReviewStatisticsModel? statistics,
    bool clearStatistics = false,
    int? currentPage,
    bool? hasNextPage,
    String? errorMessage,
    bool clearError = false,
    String? activeUserId,
    String? activeStoreId,
  }) {
    return MerchantReviewsState(
      loadStatus: loadStatus ?? this.loadStatus,
      activeTab: activeTab ?? this.activeTab,
      reviews: reviews ?? this.reviews,
      products: products ?? this.products,
      selectedProductId: clearSelectedProductId
          ? null
          : (selectedProductId ?? this.selectedProductId),
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      ratingFilter:
          clearRatingFilter ? null : (ratingFilter ?? this.ratingFilter),
      searchQuery: searchQuery ?? this.searchQuery,
      statistics:
          clearStatistics ? null : (statistics ?? this.statistics),
      currentPage: currentPage ?? this.currentPage,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      activeUserId: activeUserId ?? this.activeUserId,
      activeStoreId: activeStoreId ?? this.activeStoreId,
    );
  }

  @override
  List<Object?> get props => [
        loadStatus,
        activeTab,
        reviews,
        products,
        selectedProductId,
        statusFilter,
        ratingFilter,
        searchQuery,
        statistics,
        currentPage,
        hasNextPage,
        errorMessage,
        activeUserId,
        activeStoreId,
      ];
}
