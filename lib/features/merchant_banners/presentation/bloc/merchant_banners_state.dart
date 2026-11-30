import 'package:equatable/equatable.dart';
import '../../data/models/merchant_banner_model.dart';

enum MerchantBannersLoadStatus { initial, loading, loaded, error }

class MerchantBannersState extends Equatable {
  final MerchantBannersLoadStatus loadStatus;
  final List<MerchantBannerModel> banners;
  final String searchQuery;
  final bool? statusFilter; // null = All, true = Active, false = Inactive
  final BannerLinkType? linkTypeFilter;
  final String? errorMessage;
  final String? activeUserId;
  final String? activeStoreId;

  const MerchantBannersState({
    this.loadStatus = MerchantBannersLoadStatus.initial,
    this.banners = const [],
    this.searchQuery = '',
    this.statusFilter,
    this.linkTypeFilter,
    this.errorMessage,
    this.activeUserId,
    this.activeStoreId,
  });

  bool get isLoading => loadStatus == MerchantBannersLoadStatus.loading;
  bool get isError => loadStatus == MerchantBannersLoadStatus.error;

  List<MerchantBannerModel> get filteredBanners {
    final query = searchQuery.trim().toLowerCase();
    final filtered = banners.where((b) {
      if (statusFilter != null && b.isActive != statusFilter) {
        return false;
      }
      if (linkTypeFilter != null && b.linkType != linkTypeFilter) {
        return false;
      }
      if (query.isNotEmpty) {
        final titleMatch = b.title.toLowerCase().contains(query);
        final linkMatch = (b.linkValue ?? '').toLowerCase().contains(query);
        if (!titleMatch && !linkMatch) return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return filtered;
  }

  MerchantBannersState copyWith({
    MerchantBannersLoadStatus? loadStatus,
    List<MerchantBannerModel>? banners,
    String? searchQuery,
    bool? statusFilter,
    bool clearStatusFilter = false,
    BannerLinkType? linkTypeFilter,
    bool clearLinkTypeFilter = false,
    String? errorMessage,
    bool clearError = false,
    String? activeUserId,
    String? activeStoreId,
  }) {
    return MerchantBannersState(
      loadStatus: loadStatus ?? this.loadStatus,
      banners: banners ?? this.banners,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      linkTypeFilter:
          clearLinkTypeFilter ? null : (linkTypeFilter ?? this.linkTypeFilter),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      activeUserId: activeUserId ?? this.activeUserId,
      activeStoreId: activeStoreId ?? this.activeStoreId,
    );
  }

  @override
  List<Object?> get props => [
        loadStatus,
        banners,
        searchQuery,
        statusFilter,
        linkTypeFilter,
        errorMessage,
        activeUserId,
        activeStoreId,
      ];
}
