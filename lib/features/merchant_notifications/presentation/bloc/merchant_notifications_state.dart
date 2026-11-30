import 'package:equatable/equatable.dart';
import '../../data/models/notification_model.dart';

enum NotificationReadFilter {
  all,
  unread,
  read,
}

enum MerchantNotificationsStatus {
  initial,
  loading,
  loaded,
  loadingMore,
  error,
}

class MerchantNotificationsState extends Equatable {
  final MerchantNotificationsStatus status;
  final List<NotificationModel> notifications;
  final int unreadCount;
  final NotificationReadFilter filter;
  final int currentPage;
  final bool hasNextPage;
  final String? errorMessage;
  final String? activeStoreId;
  final String? activeUserId;

  const MerchantNotificationsState({
    this.status = MerchantNotificationsStatus.initial,
    this.notifications = const [],
    this.unreadCount = 0,
    this.filter = NotificationReadFilter.all,
    this.currentPage = 1,
    this.hasNextPage = false,
    this.errorMessage,
    this.activeStoreId,
    this.activeUserId,
  });

  bool get isLoading => status == MerchantNotificationsStatus.loading;
  bool get isLoadingMore => status == MerchantNotificationsStatus.loadingMore;
  bool get isError => status == MerchantNotificationsStatus.error;

  MerchantNotificationsState copyWith({
    MerchantNotificationsStatus? status,
    List<NotificationModel>? notifications,
    int? unreadCount,
    NotificationReadFilter? filter,
    int? currentPage,
    bool? hasNextPage,
    String? errorMessage,
    bool clearError = false,
    String? activeStoreId,
    String? activeUserId,
  }) {
    return MerchantNotificationsState(
      status: status ?? this.status,
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      filter: filter ?? this.filter,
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
        notifications,
        unreadCount,
        filter,
        currentPage,
        hasNextPage,
        errorMessage,
        activeStoreId,
        activeUserId,
      ];
}
