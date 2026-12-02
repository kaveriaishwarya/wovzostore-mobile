import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wovzo_mobile/features/checkout/data/datasources/checkout_remote_datasource.dart';
import 'package:wovzo_mobile/features/checkout/data/models/customer_address_model.dart';
import 'package:wovzo_mobile/features/checkout/presentation/screens/checkout_screen.dart';

class _FakeCheckoutRemoteDataSource implements CheckoutRemoteDataSource {
  Map<String, dynamic> session;
  Object? nextCouponError;

  _FakeCheckoutRemoteDataSource({required this.session});

  @override
  Future<List<CustomerAddressModel>> getAddresses() async => [
        const CustomerAddressModel(
          id: 'addr-1',
          customerId: 'cust-1',
          label: 'Home',
          fullName: 'Test Customer',
          phoneNumber: '9876543210',
          line1: '123 MG Road',
          city: 'Bengaluru',
          state: 'Karnataka',
          pinCode: '560000',
          isDefault: true,
        ),
      ];

  @override
  Future<CustomerAddressModel> addAddress(Map<String, dynamic> data) =>
      throw UnimplementedError();

  @override
  Future<Map<String, dynamic>> getOrCreateCheckout() async => session;

  @override
  Future<Map<String, dynamic>> applyCoupon({
    required String checkoutId,
    required String couponCode,
  }) async {
    if (nextCouponError != null) {
      final err = nextCouponError!;
      nextCouponError = null;
      throw err;
    }
    session = {
      ...session,
      'appliedCouponCode': couponCode.toUpperCase(),
      'summary': {
        'subtotal': 2499.0,
        'discountTotal': 500.0,
        'couponDiscount': 249.9,
        'shippingFee': 0.0,
        'taxAmount': 0.0,
        'grandTotal': 2249.1,
      },
    };
    return session;
  }

  @override
  Future<Map<String, dynamic>> removeCoupon(String checkoutId) async {
    session = {
      ...session,
      'appliedCouponCode': null,
      'summary': {
        'subtotal': 2499.0,
        'discountTotal': 500.0,
        'couponDiscount': 0.0,
        'shippingFee': 0.0,
        'taxAmount': 0.0,
        'grandTotal': 2499.0,
      },
    };
    return session;
  }

  @override
  Future<Map<String, dynamic>> updateShippingAddress({
    required String checkoutId,
    required CustomerAddressModel address,
  }) =>
      throw UnimplementedError();

  @override
  Future<Map<String, dynamic>> completeCheckout(String checkoutId) =>
      throw UnimplementedError();

  @override
  Future<Map<String, dynamic>> placeOrder(String checkoutId) =>
      throw UnimplementedError();

  @override
  Future<Map<String, dynamic>> initiatePayment({
    required String orderId,
    required int method,
    required int provider,
  }) =>
      throw UnimplementedError();

  @override
  Future<Map<String, dynamic>> verifyPayment({
    required String paymentId,
    required String gatewayOrderId,
    required String gatewayPaymentId,
    required String gatewaySignature,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> failPayment(String paymentId, {String? errorMessage}) =>
      throw UnimplementedError();

  @override
  Future<void> cancelPayment(String paymentId) => throw UnimplementedError();

  @override
  Future<void> expirePayment(String paymentId) => throw UnimplementedError();
}

Map<String, dynamic> _baseSession() => {
      'id': 'chk-1',
      'appliedCouponCode': null,
      'items': [
        {
          'id': 'item-1',
          'productName': 'Wovzo Premium Wireless Headphones',
          'variantName': 'Matte Black',
          'quantity': 1,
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
    };

DioException _problemDetailsError(String detail) => DioException(
      requestOptions: RequestOptions(path: '/api/v1/checkout/chk-1/apply-coupon'),
      response: Response(
        requestOptions: RequestOptions(path: '/api/v1/checkout/chk-1/apply-coupon'),
        statusCode: 400,
        data: {
          'title': 'Bad Request',
          'status': 400,
          'detail': detail,
        },
      ),
    );

void main() {
  testWidgets('validates empty coupon, applies SAVE10NOW with Option B pricing, and removes coupon',
      (tester) async {
    final ds = _FakeCheckoutRemoteDataSource(session: _baseSession());
    await tester.pumpWidget(MaterialApp(home: CheckoutScreen(dataSource: ds)));
    await tester.pumpAndSettle();

    expect(find.text('Promo / Coupon Code'), findsOneWidget);
    expect(find.text('Product Savings (Included)'), findsOneWidget);
    expect(find.text('₹2499.00'), findsWidgets);

    // Empty submission shows client-side validation
    final applyBtn = find.widgetWithText(ElevatedButton, 'Apply');
    await tester.ensureVisible(applyBtn);
    await tester.tap(applyBtn);
    await tester.pump();
    expect(find.text('Please enter a coupon code.'), findsOneWidget);

    // Apply valid coupon SAVE10NOW
    await tester.enterText(find.byType(TextField), 'SAVE10NOW');
    await tester.tap(applyBtn);
    await tester.pumpAndSettle();

    expect(find.text('Applied: SAVE10NOW'), findsOneWidget);
    expect(find.text('Product Savings (Included)'), findsOneWidget);
    expect(find.text('₹500.00'), findsOneWidget);
    expect(find.text('Coupon Discount (SAVE10NOW)'), findsOneWidget);
    expect(find.text('-₹249.90'), findsOneWidget);
    expect(find.text('₹2249.10'), findsOneWidget);

    // Remove coupon restores original total
    final removeBtn = find.widgetWithText(TextButton, 'Remove');
    await tester.ensureVisible(removeBtn);
    await tester.tap(removeBtn);
    await tester.pumpAndSettle();

    expect(find.text('Applied: SAVE10NOW'), findsNothing);
    expect(find.text('Coupon Discount (SAVE10NOW)'), findsNothing);
    expect(find.text('₹2249.10'), findsNothing);
  });

  testWidgets('displays backend errors for invalid, expired, and minimum-order coupons',
      (tester) async {
    final ds = _FakeCheckoutRemoteDataSource(session: _baseSession());
    await tester.pumpWidget(MaterialApp(home: CheckoutScreen(dataSource: ds)));
    await tester.pumpAndSettle();

    for (final msg in [
      'Coupon code is invalid.',
      'This coupon has expired.',
      'Minimum order amount of ₹5000.00 is required for this coupon.',
    ]) {
      ds.nextCouponError = _problemDetailsError(msg);
      await tester.enterText(find.byType(TextField), 'BADCODE');
      final applyBtn = find.widgetWithText(ElevatedButton, 'Apply');
      await tester.ensureVisible(applyBtn);
      await tester.tap(applyBtn);
      await tester.pumpAndSettle();
      expect(find.text(msg), findsOneWidget);
    }
  });
}
