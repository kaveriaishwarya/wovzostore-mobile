import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wovzo_mobile/features/analytics/data/models/paged_result_model.dart';
import 'package:wovzo_mobile/features/customer_notifications/presentation/screens/customer_notifications_screen.dart';
import 'package:wovzo_mobile/features/merchant_notifications/data/models/notification_model.dart';
import 'package:wovzo_mobile/features/merchant_notifications/domain/repositories/notification_repository.dart';
import 'package:wovzo_mobile/features/merchant_notifications/presentation/bloc/merchant_notifications_cubit.dart';

class _FakeNotificationRepository implements NotificationRepository {
  List<NotificationModel> items;

  _FakeNotificationRepository(this.items);

  @override
  Future<PagedResult<NotificationModel>> getMyNotifications({
    int page = 1,
    int pageSize = 20,
    bool? isRead,
  }) async {
    final filtered = isRead == null ? items : items.where((n) => n.isRead == isRead).toList();
    return PagedResult<NotificationModel>(
      data: filtered,
      pageNumber: page,
      pageSize: pageSize,
      totalCount: filtered.length,
      totalPages: 1,
      hasPreviousPage: false,
      hasNextPage: false,
    );
  }

  @override
  Future<int> getUnreadCount() async => items.where((n) => !n.isRead).length;

  @override
  Future<NotificationModel> markAsRead(String notificationId) async {
    items = items
        .map((n) => n.id == notificationId
            ? NotificationModel(
                id: n.id,
                recipientId: n.recipientId,
                subject: n.subject,
                body: n.body,
                isRead: true,
                eventType: n.eventType,
                referenceType: n.referenceType,
                referenceId: n.referenceId,
                createdAtUtc: n.createdAtUtc,
              )
            : n)
        .toList();
    return items.firstWhere((n) => n.id == notificationId);
  }

  @override
  Future<int> markAllAsRead() async {
    items = items
        .map((n) => NotificationModel(
              id: n.id,
              recipientId: n.recipientId,
              subject: n.subject,
              body: n.body,
              isRead: true,
              eventType: n.eventType,
              referenceType: n.referenceType,
              referenceId: n.referenceId,
              createdAtUtc: n.createdAtUtc,
            ))
        .toList();
    return items.length;
  }

  @override
  Future<void> deleteNotification(String notificationId) async {}
}

void main() {
  testWidgets('CustomerNotificationsScreen renders unread badge and marks all read', (tester) async {
    final repo = _FakeNotificationRepository([
      NotificationModel(
        id: 'n1',
        recipientId: 'r1',
        subject: 'Order Confirmed',
        body: 'Your order WVZ-001 has been confirmed.',
        isRead: false,
        eventType: 'OrderConfirmed',
        referenceType: 'Order',
        referenceId: 'o1',
        createdAtUtc: DateTime.utc(2026, 12, 1),
      ),
    ]);
    final cubit = MerchantNotificationsCubit(repository: repo);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const CustomerNotificationsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Order Confirmed'), findsOneWidget);
    expect(find.text('Mark all read'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(find.text('Mark all read'), findsNothing);
  });
}
