import 'package:equatable/equatable.dart';
import '../../data/models/support_ticket_models.dart';

enum MerchantSupportListStatus {
  initial,
  loading,
  loaded,
  loadingMore,
  error,
}

class MerchantSupportListState extends Equatable {
  final MerchantSupportListStatus status;
  final List<SupportTicketSummaryModel> tickets;
  final SupportTicketStatus? statusFilter;
  final SupportTicketPriority? priorityFilter;
  final String searchQuery;
  final int currentPage;
  final bool hasNextPage;
  final String? errorMessage;
  final String? activeStoreId;
  final String? activeUserId;

  const MerchantSupportListState({
    this.status = MerchantSupportListStatus.initial,
    this.tickets = const [],
    this.statusFilter,
    this.priorityFilter,
    this.searchQuery = '',
    this.currentPage = 1,
    this.hasNextPage = false,
    this.errorMessage,
    this.activeStoreId,
    this.activeUserId,
  });

  bool get isLoading => status == MerchantSupportListStatus.loading;
  bool get isLoadingMore => status == MerchantSupportListStatus.loadingMore;
  bool get isError => status == MerchantSupportListStatus.error;

  MerchantSupportListState copyWith({
    MerchantSupportListStatus? status,
    List<SupportTicketSummaryModel>? tickets,
    SupportTicketStatus? statusFilter,
    bool clearStatusFilter = false,
    SupportTicketPriority? priorityFilter,
    bool clearPriorityFilter = false,
    String? searchQuery,
    int? currentPage,
    bool? hasNextPage,
    String? errorMessage,
    bool clearError = false,
    String? activeStoreId,
    String? activeUserId,
  }) {
    return MerchantSupportListState(
      status: status ?? this.status,
      tickets: tickets ?? this.tickets,
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      priorityFilter:
          clearPriorityFilter ? null : (priorityFilter ?? this.priorityFilter),
      searchQuery: searchQuery ?? this.searchQuery,
      currentPage: currentPage ?? this.currentPage,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      activeStoreId: activeStoreId ?? this.activeStoreId,
      activeUserId: activeUserId ?? this.activeUserId,
    );
  }

  @override
  List<Object?> get props => [
        status,
        tickets,
        statusFilter,
        priorityFilter,
        searchQuery,
        currentPage,
        hasNextPage,
        errorMessage,
        activeStoreId,
        activeUserId,
      ];
}
