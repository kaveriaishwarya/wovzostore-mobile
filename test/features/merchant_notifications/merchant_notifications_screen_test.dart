import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wovzo_mobile/features/merchant_notifications/presentation/bloc/merchant_notifications_cubit.dart';
import 'package:wovzo_mobile/features/merchant_notifications/presentation/screens/merchant_notifications_screen.dart';
import 'package:wovzo_mobile/features/merchant_notifications/presentation/widgets/notification_bell_button.dart';

import 'merchant_notifications_cubit_test.dart';

void main() {
  group('Merchant Notifications UI Tests', () {
    late FakeNotificationRepository repository;
    late MerchantNotificationsCubit cubit;

    setUp(() {
      repository = FakeNotificationRepository();
      cubit = MerchantNotificationsCubit(repository: repository);
    });

    tearDown(() => cubit.close());

    testWidgets('NotificationBellButton displays unread count badge and hides when zero', (tester) async {
      await cubit.fetchUnreadCount();

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<MerchantNotificationsCubit>.value(
            value: cubit,
            child: Scaffold(
              appBar: AppBar(
                actions: [
                  NotificationBellButton(onPressed: () {}),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('merchant_notification_badge')), findsOneWidget);
      expect(find.text('2'), findsOneWidget);

      await cubit.markAllAsRead();
      await tester.pump();
      expect(find.byKey(const Key('merchant_notification_badge')), findsNothing);
    });

    testWidgets('MerchantNotificationsScreen renders notifications, filters, and supports mark all read', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MerchantNotificationsScreen(cubit: cubit),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('New order WVZ-1001'), findsOneWidget);
      expect(find.text('Low stock alert: SKU-1'), findsOneWidget);
      expect(find.byKey(const Key('mark_all_read_button')), findsOneWidget);

      await tester.tap(find.byKey(const Key('mark_all_read_button')));
      await tester.pumpAndSettle();
      expect(cubit.state.unreadCount, 0);
      expect(find.byKey(const Key('mark_all_read_button')), findsNothing);
    });

    testWidgets('MerchantNotificationsScreen shows empty state and error retry', (tester) async {
      repository.shouldThrow = true;
      await tester.pumpWidget(
        MaterialApp(
          home: MerchantNotificationsScreen(cubit: cubit),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Network error'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      repository.shouldThrow = false;
      repository.items = [];
      repository.unreadCount = 0;

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('No notifications yet'), findsOneWidget);
    });

    testWidgets('MerchantNotificationsScreen navigates on supported notification tap', (tester) async {
      String? navigatedRoute;
      await tester.pumpWidget(
        MaterialApp(
          home: MerchantNotificationsScreen(
            cubit: cubit,
            onNavigate: (route) => navigatedRoute = route,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('New order WVZ-1001'));
      await tester.pumpAndSettle();

      expect(navigatedRoute, '/business/orders/o1');
      expect(cubit.state.unreadCount, 1);
    });
  });
}
