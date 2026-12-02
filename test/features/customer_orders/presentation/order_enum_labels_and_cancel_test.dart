import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wovzo_mobile/core/network/api_exception.dart';
import 'package:wovzo_mobile/features/customer_orders/domain/repositories/customer_order_repository.dart';
import 'package:wovzo_mobile/features/customer_orders/presentation/bloc/customer_order_detail_cubit.dart';
import 'package:wovzo_mobile/features/customer_orders/presentation/screens/customer_order_detail_screen.dart';
import 'package:wovzo_mobile/features/customer_orders/presentation/utils/order_enum_labels.dart';

class _FakeCustomerOrderRepository implements CustomerOrderRepository {
  Map<String, dynamic> order;
  Object? cancelError;

  _FakeCustomerOrderRepository({required this.order});

  @override
  Future<Map<String, dynamic>> getOrderDetail(String orderId) async => order;

  @override
  Future<List<Map<String, dynamic>>> getOrderShipments(String orderId) async =>
      const [];

  @override
  Future<List<Map<String, dynamic>>> getOrderReturns(String orderId) async =>
      const [];

  @override
  Future<Map<String, dynamic>> cancelOrder(String orderId, String reason) async {
    if (cancelError != null) {
      final err = cancelError!;
      cancelError = null;
      throw err;
    }
    order = {
      ...order,
      'status': 10,
      'statusHistory': [
        ...(order['statusHistory'] as List<dynamic>? ?? const []),
        {'status': 10, 'changedAtUtc': '2026-12-02T10:00:00Z'},
      ],
    };
    return order;
  }

  @override
  Future<Map<String, dynamic>> requestReturn(
    String orderId, {
    required String reason,
    int type = 1,
    int returnWindowDays = 7,
  }) =>
      throw UnimplementedError();

  @override
  Future<Map<String, dynamic>> cancelReturn(String returnId) =>
      throw UnimplementedError();

  @override
  Future<String> getInvoiceHtml(String orderId) => throw UnimplementedError();
}

Map<String, dynamic> _sampleOrder({int status = 1}) => {
      'id': 'ord-1',
      'orderNumber': 'WVZ-20261201-0002',
      'status': status,
      'paymentMethod': 2,
      'paymentStatus': 1,
      'createdAt': '2026-12-01T18:56:49Z',
      'items': [
        {
          'productName': 'Wovzo Premium Wireless Headphones',
          'quantity': 1,
          'unitPrice': 2499.0,
          'lineTotal': 2499.0,
        },
      ],
      'summary': {
        'subtotal': 2499.0,
        'discountTotal': 500.0,
        'couponDiscount': 0.0,
        'shippingFee': 0.0,
        'taxAmount': 0.0,
        'grandTotal': 2499.0,
      },
      'statusHistory': [
        {'status': 1, 'changedAtUtc': '2026-12-01T18:56:49Z'},
        if (status != 1) {'status': status, 'changedAtUtc': '2026-12-02T09:00:00Z'},
      ],
    };

void main() {
  group('OrderEnumLabels', () {
    test('maps all OrderStatus codes and names', () {
      expect(OrderEnumLabels.orderStatus(0), 'Pending');
      expect(OrderEnumLabels.orderStatus(1), 'Placed');
      expect(OrderEnumLabels.orderStatus(2), 'Confirmed');
      expect(OrderEnumLabels.orderStatus(3), 'Packed');
      expect(OrderEnumLabels.orderStatus(4), 'Shipped');
      expect(OrderEnumLabels.orderStatus(5), 'Out for Delivery');
      expect(OrderEnumLabels.orderStatus(6), 'Delivered');
      expect(OrderEnumLabels.orderStatus(7), 'Processing');
      expect(OrderEnumLabels.orderStatus(10), 'Cancelled');
      expect(OrderEnumLabels.orderStatus(20), 'Return Requested');
      expect(OrderEnumLabels.orderStatus(21), 'Return Approved');
      expect(OrderEnumLabels.orderStatus(22), 'Returned');
      expect(OrderEnumLabels.orderStatus(30), 'Refund Initiated');
      expect(OrderEnumLabels.orderStatus(31), 'Refunded');
      expect(OrderEnumLabels.orderStatus('OutForDelivery'), 'Out for Delivery');
    });

    test('maps all PaymentStatus and PaymentMethod codes and names', () {
      expect(OrderEnumLabels.paymentStatus(1), 'Pending');
      expect(OrderEnumLabels.paymentStatus(2), 'Paid');
      expect(OrderEnumLabels.paymentStatus(3), 'Failed');
      expect(OrderEnumLabels.paymentStatus(4), 'Refunded');
      expect(OrderEnumLabels.paymentStatus(5), 'Partially Refunded');
      expect(OrderEnumLabels.paymentStatus(6), 'Authorized');
      expect(OrderEnumLabels.paymentStatus(7), 'Captured');
      expect(OrderEnumLabels.paymentStatus(8), 'Cancelled');
      expect(OrderEnumLabels.paymentStatus(9), 'Refund Pending');
      expect(OrderEnumLabels.paymentStatus(10), 'Expired');

      expect(OrderEnumLabels.paymentMethod(1), 'Online');
      expect(OrderEnumLabels.paymentMethod(2), 'Cash on Delivery');
      expect(OrderEnumLabels.paymentMethod(3), 'Card');
      expect(OrderEnumLabels.paymentMethod(4), 'UPI');
      expect(OrderEnumLabels.paymentMethod(5), 'Net Banking');
      expect(OrderEnumLabels.paymentMethod(6), 'Wallet');
    });

    test('canCancelOrder allows only Pending(0), Placed(1), Confirmed(2)', () {
      expect(CustomerOrderDetailCubit.canCancelOrder(0), isTrue);
      expect(CustomerOrderDetailCubit.canCancelOrder(1), isTrue);
      expect(CustomerOrderDetailCubit.canCancelOrder(2), isTrue);
      expect(CustomerOrderDetailCubit.canCancelOrder('Confirmed'), isTrue);
      expect(CustomerOrderDetailCubit.canCancelOrder(7), isFalse);
      expect(CustomerOrderDetailCubit.canCancelOrder(3), isFalse);
      expect(CustomerOrderDetailCubit.canCancelOrder(4), isFalse);
      expect(CustomerOrderDetailCubit.canCancelOrder(6), isFalse);
      expect(CustomerOrderDetailCubit.canCancelOrder(10), isFalse);
    });

    test('maps all ShipmentStatus, ReturnStatus, and RefundStatus codes and names', () {
      expect(OrderEnumLabels.shipmentStatus(0), 'Pending');
      expect(OrderEnumLabels.shipmentStatus(1), 'Packed');
      expect(OrderEnumLabels.shipmentStatus(2), 'Ready for Dispatch');
      expect(OrderEnumLabels.shipmentStatus(3), 'Shipped');
      expect(OrderEnumLabels.shipmentStatus(4), 'In Transit');
      expect(OrderEnumLabels.shipmentStatus(5), 'Out for Delivery');
      expect(OrderEnumLabels.shipmentStatus(6), 'Delivered');
      expect(OrderEnumLabels.shipmentStatus(7), 'Failed Delivery');
      expect(OrderEnumLabels.shipmentStatus(8), 'Returned');
      expect(OrderEnumLabels.shipmentStatus(9), 'Cancelled');
      expect(OrderEnumLabels.shipmentStatus('OutForDelivery'), 'Out for Delivery');

      expect(OrderEnumLabels.returnStatus(1), 'Requested');
      expect(OrderEnumLabels.returnStatus(2), 'Approved');
      expect(OrderEnumLabels.returnStatus(3), 'Rejected');
      expect(OrderEnumLabels.returnStatus(4), 'Received');
      expect(OrderEnumLabels.returnStatus(5), 'Refund Pending');
      expect(OrderEnumLabels.returnStatus(6), 'Refunded');
      expect(OrderEnumLabels.returnStatus(7), 'Cancelled');

      expect(OrderEnumLabels.refundStatus(0), 'None');
      expect(OrderEnumLabels.refundStatus(1), 'Pending');
      expect(OrderEnumLabels.refundStatus(2), 'Completed');
      expect(OrderEnumLabels.refundStatus(3), 'Failed');

      expect(CustomerOrderDetailCubit.canCancelReturn(1), isTrue);
      expect(CustomerOrderDetailCubit.canCancelReturn('Requested'), isTrue);
      expect(CustomerOrderDetailCubit.canCancelReturn(2), isFalse);
      expect(CustomerOrderDetailCubit.canCancelReturn(7), isFalse);
    });
  });

  group('CustomerOrderDetailScreen labels and cancellation', () {
    testWidgets('renders readable labels and cancels eligible Placed(1) order with confirmation',
        (tester) async {
      final repo = _FakeCustomerOrderRepository(order: _sampleOrder(status: 1));
      final cubit = CustomerOrderDetailCubit(repository: repo);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: const CustomerOrderDetailScreen(orderId: 'ord-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Placed'), findsWidgets);
      expect(find.text('Payment: Cash on Delivery (Pending)'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();

      final cancelBtn = find.text('Cancel Order');
      expect(cancelBtn, findsOneWidget);
      await tester.tap(cancelBtn);
      await tester.pumpAndSettle();

      expect(find.text('Cancellation Reason'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Ordered by mistake');
      await tester.tap(find.text('Cancel Order').last);
      await tester.pumpAndSettle();

      expect(find.text('Order cancelled successfully.'), findsOneWidget);
      expect(find.text('Cancelled'), findsWidgets);
      expect(find.text('Cancel Order'), findsNothing);
    });

    testWidgets('shows error snackbar when cancellation is rejected by backend',
        (tester) async {
      final repo = _FakeCustomerOrderRepository(order: _sampleOrder(status: 2));
      repo.cancelError = const ApiValidationException(
        message: 'Order cannot be cancelled in current state.',
      );
      final cubit = CustomerOrderDetailCubit(repository: repo);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: const CustomerOrderDetailScreen(orderId: 'ord-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();

      final cancelBtn = find.text('Cancel Order');
      await tester.tap(cancelBtn);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), 'Changed mind');
      await tester.tap(find.text('Cancel Order').last);
      await tester.pumpAndSettle();

      expect(find.text('Order cannot be cancelled in current state.'), findsOneWidget);
      expect(find.text('Confirmed'), findsWidgets);
    });

    testWidgets('hides Cancel Order button for ineligible Processing(7) status',
        (tester) async {
      final repo = _FakeCustomerOrderRepository(order: _sampleOrder(status: 7));
      final cubit = CustomerOrderDetailCubit(repository: repo);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: const CustomerOrderDetailScreen(orderId: 'ord-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Processing'), findsWidgets);
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(find.text('Cancel Order'), findsNothing);
    });
  });
}
