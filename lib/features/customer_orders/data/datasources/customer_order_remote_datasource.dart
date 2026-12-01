import 'package:dio/dio.dart';

abstract class CustomerOrderRemoteDataSource {
  Future<Map<String, dynamic>> getOrderDetail(String orderId);
  Future<List<Map<String, dynamic>>> getOrderShipments(String orderId);
  Future<List<Map<String, dynamic>>> getOrderReturns(String orderId);
  Future<Map<String, dynamic>> cancelOrder(String orderId, String reason);
  Future<Map<String, dynamic>> requestReturn(
    String orderId, {
    required String reason,
    int type = 1,
    int returnWindowDays = 7,
  });
  Future<Map<String, dynamic>> cancelReturn(String returnId);
  Future<String> getInvoiceHtml(String orderId);
}

class CustomerOrderRemoteDataSourceImpl implements CustomerOrderRemoteDataSource {
  final Dio _dio;

  CustomerOrderRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<Map<String, dynamic>> getOrderDetail(String orderId) async {
    final response = await _dio.get('/api/v1/orders/$orderId');
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<List<Map<String, dynamic>>> getOrderShipments(String orderId) async {
    final response = await _dio.get('/api/v1/shipments/order/$orderId');
    final list = response.data as List<dynamic>? ?? const [];
    return list.map((e) => e as Map<String, dynamic>).toList();
  }

  @override
  Future<List<Map<String, dynamic>>> getOrderReturns(String orderId) async {
    final response = await _dio.get('/api/v1/returns/order/$orderId');
    final list = response.data as List<dynamic>? ?? const [];
    return list.map((e) => e as Map<String, dynamic>).toList();
  }

  @override
  Future<Map<String, dynamic>> cancelOrder(String orderId, String reason) async {
    final response = await _dio.post(
      '/api/v1/orders/$orderId/cancel',
      data: {'reason': reason},
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> requestReturn(
    String orderId, {
    required String reason,
    int type = 1,
    int returnWindowDays = 7,
  }) async {
    final response = await _dio.post(
      '/api/v1/orders/$orderId/request-return',
      data: {
        'reason': reason,
        'type': type,
        'returnWindowDays': returnWindowDays,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> cancelReturn(String returnId) async {
    final response = await _dio.post('/api/v1/returns/$returnId/cancel');
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<String> getInvoiceHtml(String orderId) async {
    final response = await _dio.get<String>(
      '/api/v1/orders/$orderId/invoice',
      options: Options(responseType: ResponseType.plain),
    );
    return response.data ?? '';
  }
}
