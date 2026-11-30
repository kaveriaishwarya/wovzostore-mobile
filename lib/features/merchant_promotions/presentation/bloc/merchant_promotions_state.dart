import 'package:equatable/equatable.dart';
import '../../data/models/promotion_model.dart';

enum MerchantPromotionsStatus { initial, loading, loaded, error }

class MerchantPromotionsState extends Equatable {
  final MerchantPromotionsStatus status;
  final List<PromotionModel> promotions;
  final String searchQuery;
  final PromotionType? promotionTypeFilter;
  final DiscountType? discountTypeFilter;
  final PromotionStatus? statusFilter;
  final int visibleCount;
  final String? errorMessage;
  final String? lookupError;
  final bool isLookingUp;
  final String? activeUserId;
  final String? activeStoreId;

  static const int pageSize = 15;

  const MerchantPromotionsState({
    this.status = MerchantPromotionsStatus.initial,
    this.promotions = const [],
    this.searchQuery = '',
    this.promotionTypeFilter,
    this.discountTypeFilter,
    this.statusFilter,
    this.visibleCount = pageSize,
    this.errorMessage,
    this.lookupError,
    this.isLookingUp = false,
    this.activeUserId,
    this.activeStoreId,
  });

  bool get isLoading => status == MerchantPromotionsStatus.loading;
  bool get isLoaded => status == MerchantPromotionsStatus.loaded;
  bool get isError => status == MerchantPromotionsStatus.error;

  List<PromotionModel> get filteredPromotions {
    final query = searchQuery.trim().toLowerCase();
    return promotions.where((p) {
      if (promotionTypeFilter != null &&
          p.promotionType != promotionTypeFilter) {
        return false;
      }
      if (discountTypeFilter != null && p.discountType != discountTypeFilter) {
        return false;
      }
      if (statusFilter != null && p.status != statusFilter) {
        return false;
      }
      if (query.isNotEmpty) {
        final codeMatch = p.promotionCode.toLowerCase().contains(query);
        final nameMatch = p.name.toLowerCase().contains(query);
        final descMatch =
            (p.description ?? '').toLowerCase().contains(query);
        if (!codeMatch && !nameMatch && !descMatch) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  List<PromotionModel> get paginatedPromotions {
    final filtered = filteredPromotions;
    if (filtered.length <= visibleCount) return filtered;
    return filtered.sublist(0, visibleCount);
  }

  bool get hasMore => filteredPromotions.length > visibleCount;

  MerchantPromotionsState copyWith({
    MerchantPromotionsStatus? status,
    List<PromotionModel>? promotions,
    String? searchQuery,
    PromotionType? promotionTypeFilter,
    bool clearPromotionTypeFilter = false,
    DiscountType? discountTypeFilter,
    bool clearDiscountTypeFilter = false,
    PromotionStatus? statusFilter,
    bool clearStatusFilter = false,
    int? visibleCount,
    String? errorMessage,
    bool clearError = false,
    String? lookupError,
    bool clearLookupError = false,
    bool? isLookingUp,
    String? activeUserId,
    String? activeStoreId,
  }) {
    return MerchantPromotionsState(
      status: status ?? this.status,
      promotions: promotions ?? this.promotions,
      searchQuery: searchQuery ?? this.searchQuery,
      promotionTypeFilter: clearPromotionTypeFilter
          ? null
          : (promotionTypeFilter ?? this.promotionTypeFilter),
      discountTypeFilter: clearDiscountTypeFilter
          ? null
          : (discountTypeFilter ?? this.discountTypeFilter),
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      visibleCount: visibleCount ?? this.visibleCount,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lookupError:
          clearLookupError ? null : (lookupError ?? this.lookupError),
      isLookingUp: isLookingUp ?? this.isLookingUp,
      activeUserId: activeUserId ?? this.activeUserId,
      activeStoreId: activeStoreId ?? this.activeStoreId,
    );
  }

  @override
  List<Object?> get props => [
        status,
        promotions,
        searchQuery,
        promotionTypeFilter,
        discountTypeFilter,
        statusFilter,
        visibleCount,
        errorMessage,
        lookupError,
        isLookingUp,
        activeUserId,
        activeStoreId,
      ];
}
