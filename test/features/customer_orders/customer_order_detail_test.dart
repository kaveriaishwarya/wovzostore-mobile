import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wovzo_mobile/features/customer_orders/domain/repositories/customer_order_repository.dart';
import 'package:wovzo_mobile/features/customer_orders/presentation/bloc/customer_order_detail_cubit.dart';
import 'package:wovzo_mobile/features/customer_orders/presentation/screens/customer_order_detail_screen.dart';

class _FakeCustomerOrderRepository implements CustomerOrderRepository {
  Map<String, dynamic> order;
  List<Map<String, dynamic>> shipments;
  List<Map<String, dynamic>> returns;

  _FakeCustomerOrderRepository({
    required this.order,
    this.shipments = const [],
  }) : returns = const [];

  @override
  Future<Map<String, dynamic>> getOrderDetail(String orderId) async => order;

  @override
  Future<List<Map<String, dynamic>>> getOrderShipments(String orderId) async => shipments;

  @override
  Future<List<Map<String, dynamic>>> getOrderReturns(String orderId) async => returns;

  @override
  Future<Map<String, dynamic>> cancelOrder(String orderId, String reason) async {
    order = {...order, 'status': 'Cancelled'};
    return order;
  }

  @override
  Future<Map<String, dynamic>> requestReturn(
    String orderId, {
    required String reason,
    int type = 1,
    int returnWindowDays = 7,
  }) async {
    returns = [
      {'id': 'ret-1', 'returnNumber': 'RET-001', 'status': 'Requested', 'refundStatus': 'Pending'}
    ];
    return order;
  }

  @override
  Future<Map<String, dynamic>> cancelReturn(String returnId) async {
    returns = [];
    return {};
  }

  @override
  Future<String> getInvoiceHtml(String orderId) async => '<html><body>Invoice WVZ-001</body></html>';
}

void main() {
  test('Order eligibility helpers match backend rules', () {
    expect(CustomerOrderDetailCubit.canCancelOrder('Placed'), isTrue);
    expect(CustomerOrderDetailCubit.canCancelOrder('Confirmed'), isTrue);
    expect(CustomerOrderDetailCubit.canCancelOrder('Delivered'), isFalse);

    expect(CustomerOrderDetailCubit.canRequestReturn('Delivered'), isTrue);
    expect(CustomerOrderDetailCubit.canRequestReturn('Placed'), isFalse);

    expect(CustomerOrderDetailCubit.canCancelReturn('Requested'), isTrue);
    expect(CustomerOrderDetailCubit.canCancelReturn('Approved'), isFalse);
  });

  testWidgets('CustomerOrderDetailScreen renders Option B totals and Cancel button for Placed order',
      (tester) async {
    final repo = _FakeCustomerOrderRepository(
      order: {
        'id': 'o1',
        'orderNumber': 'WVZ-20261201-0001',
        'status': 'Placed',
        'createdAt': '2026-12-01T10:00:00Z',
        'paymentMethod': 'CashOnDelivery',
        'paymentStatus': 'Pending',
        'couponCode': 'SAVE10NOW',
        'items': [
          {'productName': 'Wovzo Headphones', 'quantity': 1, 'unitPrice': 2499.0, 'lineTotal': 2499.0},
        ],
        'summary': {
          'subtotal': 2499.0,
          'discountTotal': 500.0,
          'couponDiscount': 249.90,
          'shippingFee': 0.0,
          'taxAmount': 0.0,
          'grandTotal': 2249.10,
        },
      },
    );
    final cubit = CustomerOrderDetailCubit(repository: repo);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const CustomerOrderDetailScreen(orderId: 'o1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('WVZ-20261201-0001'), findsOneWidget);
    expect(find.text('Product Savings (Included)'), findsOneWidget);
    expect(find.text('₹500.00'), findsOneWidget);
    expect(find.text('-₹249.90'), findsOneWidget);
    expect(find.text('₹2249.10'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Cancel Order'), 200);
    expect(find.text('Cancel Order'), findsOneWidget);
    expect(find.text('Request Return'), findsNothing);
  });

  testWidgets('CustomerOrderDetailScreen renders Request Return for Delivered order', (tester) async {
    final repo = _FakeCustomerOrderRepository(
      order: {
        'id': 'o2',
        'orderNumber': 'WVZ-20261201-0002',
        'status': 'Delivered',
        'createdAt': '2026-12-01T10:00:00Z',
        'paymentMethod': 'CashOnDelivery',
        'paymentStatus': 'Paid',
        'items': [
          {'productName': 'Wovzo Headphones', 'quantity': 1, 'unitPrice': 2499.0, 'lineTotal': 2499.0},
        ],
        'summary': {
          'subtotal': 2499.0,
          'discountTotal': 500.0,
          'couponDiscount': 0.0,
          'shippingFee': 0.0,
          'taxAmount': 0.0,
          'grandTotal': 2499.0,
        },
      },
      shipments: [
        {'trackingNumber': 'TRK-123', 'carrier': 'Delhivery', 'status': 'Delivered'},
      ],
    );
    final cubit = CustomerOrderDetailCubit(repository: repo);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const CustomerOrderDetailScreen(orderId: 'o2'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Tracking: TRK-123'), 200);
    expect(find.text('Tracking: TRK-123'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Request Return'), 200);
    expect(find.text('Request Return'), findsOneWidget);
    expect(find.text('Cancel Order'), findsNothing);
  });
}
