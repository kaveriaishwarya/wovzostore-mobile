import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/repositories/notification_repository.dart';
import 'merchant_notifications_state.dart';

class MerchantNotificationsCubit extends Cubit<MerchantNotificationsState> {
  final NotificationRepository _repository;
  static const int _pageSize = 20;

  MerchantNotificationsCubit({required NotificationRepository repository})
      : _repository = repository,
        super(const MerchantNotificationsState());

  bool? _isReadParam(NotificationReadFilter filter) {
    switch (filter) {
      case NotificationReadFilter.all:
        return null;
      case NotificationReadFilter.unread:
        return false;
      case NotificationReadFilter.read:
        return true;
    }
  }

  /// Synchronizes the active user and store context, clearing cached notifications
  /// whenever the account or store changes.
  Future<void> syncContext({String? userId, String? storeId}) async {
    if (userId == null || userId.isEmpty || storeId == null || storeId.isEmpty) {
      clear();
      return;
    }

    final contextChanged =
        state.activeUserId != userId || state.activeStoreId != storeId;

    if (contextChanged) {
      final wasLoaded = state.status == MerchantNotificationsStatus.loaded;
      emit(MerchantNotificationsState(
        activeUserId: userId,
        activeStoreId: storeId,
      ));
      await fetchUnreadCount();
      if (wasLoaded) {
        await loadNotifications();
      }
      return;
    }

    if (state.status == MerchantNotificationsStatus.initial) {
      await fetchUnreadCount();
    }
  }

  /// Fetches only the unread notification badge count.
  Future<void> fetchUnreadCount() async {
    try {
      final count = await _repository.getUnreadCount();
      emit(state.copyWith(unreadCount: count));
    } catch (_) {
      // Badge count fetch failures are non-fatal
    }
  }

  /// Loads page 1 of notifications for the current filter and refreshes unread count.
  Future<void> loadNotifications({
    NotificationReadFilter? filter,
  }) async {
    final nextFilter = filter ?? state.filter;
    emit(state.copyWith(
      status: MerchantNotificationsStatus.loading,
      filter: nextFilter,
      currentPage: 1,
      clearError: true,
    ));

    try {
      final result = await _repository.getMyNotifications(
        page: 1,
        pageSize: _pageSize,
        isRead: _isReadParam(nextFilter),
      );
      final unreadCount = await _repository.getUnreadCount();

      emit(state.copyWith(
        status: MerchantNotificationsStatus.loaded,
        notifications: result.data,
        unreadCount: unreadCount,
        currentPage: result.pageNumber,
        hasNextPage: result.hasNextPage,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantNotificationsStatus.error,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantNotificationsStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  /// Loads the next page of notifications when pagination is available.
  Future<void> loadMore() async {
    if (!state.hasNextPage || state.isLoadingMore || state.isLoading) return;

    emit(state.copyWith(status: MerchantNotificationsStatus.loadingMore));
    try {
      final nextPage = state.currentPage + 1;
      final result = await _repository.getMyNotifications(
        page: nextPage,
        pageSize: _pageSize,
        isRead: _isReadParam(state.filter),
      );

      emit(state.copyWith(
        status: MerchantNotificationsStatus.loaded,
        notifications: [...state.notifications, ...result.data],
        currentPage: result.pageNumber,
        hasNextPage: result.hasNextPage,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantNotificationsStatus.loaded,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantNotificationsStatus.loaded,
        errorMessage: e.toString(),
      ));
    }
  }

  /// Marks an individual notification as read and refreshes the unread badge count.
  Future<void> markAsRead(String notificationId) async {
    final target = state.notifications.where((n) => n.id == notificationId).firstOrNull;
    if (target != null && target.isRead) return;

    try {
      final updated = await _repository.markAsRead(notificationId);
      final updatedList = state.filter == NotificationReadFilter.unread
          ? state.notifications.where((n) => n.id != notificationId).toList()
          : state.notifications
              .map((n) => n.id == notificationId ? updated : n)
              .toList();

      final nextUnread = (state.unreadCount > 0) ? state.unreadCount - 1 : 0;
      emit(state.copyWith(
        notifications: updatedList,
        unreadCount: nextUnread,
      ));
      await fetchUnreadCount();
    } catch (_) {
      // Keep UI stable if markAsRead fails transiently
    }
  }

  /// Marks all notifications as read for the active merchant & store.
  Future<void> markAllAsRead() async {
    try {
      await _repository.markAllAsRead();
      final now = DateTime.now().toUtc();
      final updatedList = state.filter == NotificationReadFilter.unread
          ? <Never>[]
          : state.notifications
              .map((n) => n.isRead ? n : n.copyWith(isRead: true, readAtUtc: now))
              .toList();

      emit(state.copyWith(
        notifications: updatedList,
        unreadCount: 0,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(errorMessage: e.message));
    }
  }

  /// Deletes a notification and updates the unread count if needed.
  Future<void> deleteNotification(String notificationId) async {
    final removed = state.notifications.where((n) => n.id == notificationId).firstOrNull;
    try {
      await _repository.deleteNotification(notificationId);
      final updatedList =
          state.notifications.where((n) => n.id != notificationId).toList();
      final nextUnread = (removed != null && !removed.isRead && state.unreadCount > 0)
          ? state.unreadCount - 1
          : state.unreadCount;

      emit(state.copyWith(
        notifications: updatedList,
        unreadCount: nextUnread,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(errorMessage: e.message));
    }
  }

  /// Clears all cached notifications and unread count (on logout / account switch).
  void clear() {
    emit(const MerchantNotificationsState());
  }
}
