import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/models/support_ticket_models.dart';
import '../../domain/repositories/merchant_support_repository.dart';
import 'merchant_support_list_state.dart';

class MerchantSupportListCubit extends Cubit<MerchantSupportListState> {
  final MerchantSupportRepository _repository;
  static const int _pageSize = 20;

  MerchantSupportListCubit({required MerchantSupportRepository repository})
      : _repository = repository,
        super(const MerchantSupportListState());

  Future<void> syncContext({String? userId, String? storeId}) async {
    if (userId == null || userId.isEmpty || storeId == null || storeId.isEmpty) {
      clear();
      return;
    }

    final changed =
        state.activeUserId != userId || state.activeStoreId != storeId;
    if (changed) {
      final wasLoaded = state.status == MerchantSupportListStatus.loaded;
      emit(MerchantSupportListState(
        activeUserId: userId,
        activeStoreId: storeId,
      ));
      if (wasLoaded) {
        await loadTickets();
      }
    }
  }

  Future<void> loadTickets({
    SupportTicketStatus? statusFilter,
    bool clearStatusFilter = false,
    SupportTicketPriority? priorityFilter,
    bool clearPriorityFilter = false,
    String? searchQuery,
  }) async {
    final nextStatus =
        clearStatusFilter ? null : (statusFilter ?? state.statusFilter);
    final nextPriority =
        clearPriorityFilter ? null : (priorityFilter ?? state.priorityFilter);
    final nextSearch = searchQuery ?? state.searchQuery;

    emit(state.copyWith(
      status: MerchantSupportListStatus.loading,
      statusFilter: nextStatus,
      clearStatusFilter: clearStatusFilter,
      priorityFilter: nextPriority,
      clearPriorityFilter: clearPriorityFilter,
      searchQuery: nextSearch,
      currentPage: 1,
      clearError: true,
    ));

    try {
      final result = await _repository.getAdminTickets(
        page: 1,
        pageSize: _pageSize,
        status: nextStatus?.value,
        priority: nextPriority?.value,
        search: nextSearch.trim().isEmpty ? null : nextSearch.trim(),
      );

      emit(state.copyWith(
        status: MerchantSupportListStatus.loaded,
        tickets: result.data,
        currentPage: result.pageNumber,
        hasNextPage: result.hasNextPage,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantSupportListStatus.error,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantSupportListStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> loadMore() async {
    if (!state.hasNextPage || state.isLoadingMore || state.isLoading) return;

    emit(state.copyWith(status: MerchantSupportListStatus.loadingMore));
    try {
      final nextPage = state.currentPage + 1;
      final result = await _repository.getAdminTickets(
        page: nextPage,
        pageSize: _pageSize,
        status: state.statusFilter?.value,
        priority: state.priorityFilter?.value,
        search: state.searchQuery.trim().isEmpty ? null : state.searchQuery.trim(),
      );

      emit(state.copyWith(
        status: MerchantSupportListStatus.loaded,
        tickets: [...state.tickets, ...result.data],
        currentPage: result.pageNumber,
        hasNextPage: result.hasNextPage,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantSupportListStatus.loaded,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantSupportListStatus.loaded,
        errorMessage: e.toString(),
      ));
    }
  }

  void clear() {
    emit(const MerchantSupportListState());
  }
}
