import 'package:flutter_test/flutter_test.dart';
import 'package:wovzo_mobile/features/merchant_notifications/data/models/notification_model.dart';
import 'package:wovzo_mobile/features/merchant_notifications/presentation/utils/notification_navigator.dart';

void main() {
  group('NotificationNavigator Tests', () {
    NotificationModel buildNotification({
      String? actionUrl,
      String? referenceType,
      String? referenceId,
    }) {
      return NotificationModel(
        id: 'n1',
        recipientId: 'u1',
        subject: 'Subject',
        body: 'Body',
        isRead: false,
        actionUrl: actionUrl,
        referenceType: referenceType,
        referenceId: referenceId,
        createdAtUtc: DateTime.utc(2026, 11, 30),
      );
    }

    test('resolves supported order, return, support, inventory, and product routes', () {
      expect(
        NotificationNavigator.resolveRoute(
          buildNotification(actionUrl: '/business/orders/ord-1'),
        ),
        '/business/orders/ord-1',
      );
      expect(
        NotificationNavigator.resolveRoute(
          buildNotification(actionUrl: '/business/returns/ret-1'),
        ),
        '/business/returns/ret-1',
      );
      expect(
        NotificationNavigator.resolveRoute(
          buildNotification(
            actionUrl: '/business/support/t1',
            referenceType: 'SupportTicket',
            referenceId: 't1',
          ),
        ),
        '/business/support/t1',
      );
      expect(
        NotificationNavigator.resolveRoute(
          buildNotification(actionUrl: '/business/analytics/inventory'),
        ),
        '/business/analytics/inventory',
      );
      expect(
        NotificationNavigator.resolveRoute(
          buildNotification(referenceType: 'Product'),
        ),
        '/business/products',
      );
    });

    test('returns null safely for unsupported mobile destinations', () {
      expect(
        NotificationNavigator.resolveRoute(
          buildNotification(referenceType: 'Review', referenceId: 'r1'),
        ),
        isNull,
      );
    });
  });
}
