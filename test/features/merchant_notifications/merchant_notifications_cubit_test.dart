import 'package:flutter_test/flutter_test.dart';
import 'package:wovzo_mobile/core/network/api_exception.dart';
import 'package:wovzo_mobile/features/analytics/data/models/paged_result_model.dart';
import 'package:wovzo_mobile/features/merchant_notifications/data/models/notification_model.dart';
import 'package:wovzo_mobile/features/merchant_notifications/domain/repositories/notification_repository.dart';
import 'package:wovzo_mobile/features/merchant_notifications/presentation/bloc/merchant_notifications_cubit.dart';
import 'package:wovzo_mobile/features/merchant_notifications/presentation/bloc/merchant_notifications_state.dart';

class FakeNotificationRepository implements NotificationRepository {
  bool shouldThrow = false;
  int unreadCount = 2;
  List<NotificationModel> items = [
    NotificationModel(
      id: 'n1',
      recipientId: 'u1',
      subject: 'New order WVZ-1001',
      body: 'Order WVZ-1001 placed for ₹1,499.00.',
      isRead: false,
      referenceType: 'Order',
      referenceId: 'o1',
      actionUrl: '/business/orders/o1',
      createdAtUtc: DateTime.utc(2026, 11, 30, 10, 0),
    ),
    NotificationModel(
      id: 'n2',
      recipientId: 'u1',
      subject: 'Low stock alert: SKU-1',
      body: 'SKU-1 has 2 units remaining.',
      isRead: false,
      referenceType: 'Inventory',
      actionUrl: '/business/analytics/inventory',
      createdAtUtc: DateTime.utc(2026, 11, 30, 9, 0),
    ),
  ];

  bool hasNextPageForPage1 = false;

  @override
  Future<PagedResult<NotificationModel>> getMyNotifications({
    int page = 1,
    int pageSize = 20,
    bool? isRead,
  }) async {
    if (shouldThrow) {
      throw const ApiNetworkException(message: 'Network error');
    }

    var filtered = items;
    if (isRead != null) {
      filtered = items.where((i) => i.isRead == isRead).toList();
    }

    if (page == 2) {
      return PagedResult<NotificationModel>(
        data: [
          NotificationModel(
            id: 'n3',
            recipientId: 'u1',
            subject: 'Page 2 notification',
            body: 'Loaded via pagination',
            isRead: true,
            createdAtUtc: DateTime.utc(2026, 11, 29, 8, 0),
          ),
        ],
        pageNumber: 2,
        pageSize: pageSize,
        totalCount: 3,
        totalPages: 2,
        hasPreviousPage: true,
        hasNextPage: false,
      );
    }

    return PagedResult<NotificationModel>(
      data: filtered,
      pageNumber: 1,
      pageSize: pageSize,
      totalCount: filtered.length,
      totalPages: hasNextPageForPage1 ? 2 : 1,
      hasPreviousPage: false,
      hasNextPage: hasNextPageForPage1,
    );
  }

  @override
  Future<int> getUnreadCount() async {
    if (shouldThrow) throw const ApiNetworkException(message: 'Network error');
    return unreadCount;
  }

  @override
  Future<NotificationModel> markAsRead(String notificationId) async {
    final idx = items.indexWhere((n) => n.id == notificationId);
    final updated = items[idx].copyWith(isRead: true, readAtUtc: DateTime.now().toUtc());
    items[idx] = updated;
    unreadCount = items.where((n) => !n.isRead).length;
    return updated;
  }

  @override
  Future<int> markAllAsRead() async {
    items = items.map((n) => n.copyWith(isRead: true)).toList();
    unreadCount = 0;
    return items.length;
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    items.removeWhere((n) => n.id == notificationId);
    unreadCount = items.where((n) => !n.isRead).length;
  }
}

void main() {
  group('MerchantNotificationsCubit Tests', () {
    late FakeNotificationRepository repository;
    late MerchantNotificationsCubit cubit;

    setUp(() {
      repository = FakeNotificationRepository();
      cubit = MerchantNotificationsCubit(repository: repository);
    });

    tearDown(() => cubit.close());

    test('loadNotifications loads list and unreadCount', () async {
      await cubit.loadNotifications();
      expect(cubit.state.status, MerchantNotificationsStatus.loaded);
      expect(cubit.state.notifications.length, 2);
      expect(cubit.state.unreadCount, 2);
    });

    test('empty notification list emits loaded with empty items', () async {
      repository.items = [];
      repository.unreadCount = 0;

      await cubit.loadNotifications();
      expect(cubit.state.status, MerchantNotificationsStatus.loaded);
      expect(cubit.state.notifications, isEmpty);
      expect(cubit.state.unreadCount, 0);
    });

    test('API error emits error state and retry recovers', () async {
      repository.shouldThrow = true;
      await cubit.loadNotifications();
      expect(cubit.state.status, MerchantNotificationsStatus.error);
      expect(cubit.state.errorMessage, 'Network error');

      repository.shouldThrow = false;
      await cubit.loadNotifications();
      expect(cubit.state.status, MerchantNotificationsStatus.loaded);
      expect(cubit.state.notifications.length, 2);
    });

    test('markAsRead updates item and decrements unreadCount', () async {
      await cubit.loadNotifications();
      await cubit.markAsRead('n1');

      expect(cubit.state.notifications.first.isRead, isTrue);
      expect(cubit.state.unreadCount, 1);
    });

    test('markAllAsRead marks all read and sets unreadCount to 0', () async {
      await cubit.loadNotifications();
      await cubit.markAllAsRead();

      expect(cubit.state.notifications.every((n) => n.isRead), isTrue);
      expect(cubit.state.unreadCount, 0);
    });

    test('deleteNotification removes item and updates unreadCount', () async {
      await cubit.loadNotifications();
      await cubit.deleteNotification('n1');

      expect(cubit.state.notifications.map((n) => n.id), ['n2']);
      expect(cubit.state.unreadCount, 1);
    });

    test('loadMore appends page 2 items when hasNextPage is true', () async {
      repository.hasNextPageForPage1 = true;
      await cubit.loadNotifications();
      expect(cubit.state.hasNextPage, isTrue);

      await cubit.loadMore();
      expect(cubit.state.notifications.length, 3);
      expect(cubit.state.notifications.last.id, 'n3');
      expect(cubit.state.hasNextPage, isFalse);
    });

    test('store switching and logout/account switching isolate cached state', () async {
      await cubit.syncContext(userId: 'user-a', storeId: 'store-1');
      await cubit.loadNotifications();
      expect(cubit.state.notifications.length, 2);

      // Switch store -> clears previous store notifications and fetches new store context
      repository.items = [
        NotificationModel(
          id: 's2-n1',
          recipientId: 'user-a',
          subject: 'Store 2 order',
          body: 'Store 2 notification',
          isRead: false,
          createdAtUtc: DateTime.utc(2026, 11, 30, 11, 0),
        ),
      ];
      repository.unreadCount = 1;

      await cubit.syncContext(userId: 'user-a', storeId: 'store-2');
      expect(cubit.state.activeStoreId, 'store-2');
      expect(cubit.state.notifications.map((n) => n.id), ['s2-n1']);
      expect(cubit.state.unreadCount, 1);

      // Logout clears all cached notifications
      cubit.clear();
      expect(cubit.state.status, MerchantNotificationsStatus.initial);
      expect(cubit.state.notifications, isEmpty);
      expect(cubit.state.unreadCount, 0);
      expect(cubit.state.activeUserId, isNull);
      expect(cubit.state.activeStoreId, isNull);
    });
  });
}
