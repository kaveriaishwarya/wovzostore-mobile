import 'package:dio/dio.dart';
import '../models/customer_address_model.dart';

abstract class CheckoutRemoteDataSource {
  Future<List<CustomerAddressModel>> getAddresses();
  Future<CustomerAddressModel> addAddress(Map<String, dynamic> data);
  Future<Map<String, dynamic>> getOrCreateCheckout();
  Future<Map<String, dynamic>> updateShippingAddress({
    required String checkoutId,
    required CustomerAddressModel address,
  });
  Future<Map<String, dynamic>> completeCheckout(String checkoutId);
  Future<Map<String, dynamic>> applyCoupon({
    required String checkoutId,
    required String couponCode,
  });
  Future<Map<String, dynamic>> removeCoupon(String checkoutId);
  Future<Map<String, dynamic>> placeOrder(String checkoutId);
  Future<Map<String, dynamic>> initiatePayment({
    required String orderId,
    required int method,
    required int provider,
  });
  Future<Map<String, dynamic>> verifyPayment({
    required String paymentId,
    required String gatewayOrderId,
    required String gatewayPaymentId,
    required String gatewaySignature,
  });
  Future<void> failPayment(String paymentId, {String? errorMessage});
  Future<void> cancelPayment(String paymentId);
  Future<void> expirePayment(String paymentId);
}

class CheckoutRemoteDataSourceImpl implements CheckoutRemoteDataSource {
  final Dio _dio;

  CheckoutRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<List<CustomerAddressModel>> getAddresses() async {
    final response = await _dio.get('/api/v1/customers/my/addresses');
    final list = response.data as List<dynamic>;
    return list.map((item) => CustomerAddressModel.fromJson(item as Map<String, dynamic>)).toList();
  }

  @override
  Future<CustomerAddressModel> addAddress(Map<String, dynamic> data) async {
    final response = await _dio.post('/api/v1/customers/my/addresses', data: data);
    return CustomerAddressModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Map<String, dynamic>> getOrCreateCheckout() async {
    final response = await _dio.post(
      '/api/v1/checkout/get-or-create',
      data: {'customerId': '00000000-0000-0000-0000-000000000000'},
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> updateShippingAddress({
    required String checkoutId,
    required CustomerAddressModel address,
  }) async {
    final response = await _dio.put(
      '/api/v1/checkout/$checkoutId/shipping-address',
      data: {
        'fullName': address.fullName,
        'phoneNumber': address.phoneNumber,
        'line1': address.line1,
        'line2': address.line2,
        'city': address.city,
        'state': address.state,
        'pinCode': address.pinCode,
        'country': 'India',
      },
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> completeCheckout(String checkoutId) async {
    final response = await _dio.post(
      '/api/v1/checkout/$checkoutId/complete',
      data: {'customerId': '00000000-0000-0000-0000-000000000000'},
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> applyCoupon({
    required String checkoutId,
    required String couponCode,
  }) async {
    final response = await _dio.post(
      '/api/v1/checkout/$checkoutId/apply-coupon',
      data: {'couponCode': couponCode.trim()},
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> removeCoupon(String checkoutId) async {
    final response = await _dio.delete('/api/v1/checkout/$checkoutId/coupon');
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> placeOrder(String checkoutId) async {
    final response = await _dio.post(
      '/api/v1/orders',
      data: {
        'checkoutId': checkoutId,
        'customerId': '00000000-0000-0000-0000-000000000000',
      },
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> initiatePayment({
    required String orderId,
    required int method,
    required int provider,
  }) async {
    final response = await _dio.post(
      '/api/v1/payments',
      data: {
        'orderId': orderId,
        'method': method,
        'provider': provider,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> verifyPayment({
    required String paymentId,
    required String gatewayOrderId,
    required String gatewayPaymentId,
    required String gatewaySignature,
  }) async {
    final response = await _dio.post(
      '/api/v1/payments/$paymentId/verify',
      data: {
        'gatewayOrderId': gatewayOrderId,
        'gatewayPaymentId': gatewayPaymentId,
        'gatewaySignature': gatewaySignature,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<void> failPayment(String paymentId, {String? errorMessage}) async {
    await _dio.post(
      '/api/v1/payments/$paymentId/fail',
      data: {
        'reason': 3,
        'errorMessage': errorMessage ?? 'Simulated payment failure.',
      },
    );
  }

  @override
  Future<void> cancelPayment(String paymentId) async {
    await _dio.post('/api/v1/payments/$paymentId/cancel', data: {});
  }

  @override
  Future<void> expirePayment(String paymentId) async {
    await _dio.post('/api/v1/payments/$paymentId/expire');
  }
}
