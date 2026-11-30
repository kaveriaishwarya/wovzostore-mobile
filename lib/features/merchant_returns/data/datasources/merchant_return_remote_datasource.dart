import 'package:dio/dio.dart';

abstract class MerchantReturnRemoteDataSource {
  Future<List<dynamic>> getReturns();
  Future<Map<String, dynamic>> getReturnById(String id);
  Future<void> approveReturn(String id, {String? internalNotes});
  Future<void> rejectReturn(String id, String reason);
  Future<void> receiveReturn(String id, {String? trackingNumber});
  Future<void> initiateRefund(String id, double amount, int methodValue);
  Future<void> completeRefund(String id);
}

class MerchantReturnRemoteDataSourceImpl implements MerchantReturnRemoteDataSource {
  final Dio dio;

  MerchantReturnRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<dynamic>> getReturns() async {
    final response = await dio.get('/api/v1/returns');
    final data = response.data;
    if (data is List<dynamic>) {
      return data;
    }
    if (data is Map<String, dynamic>) {
      final items = data['data'] ?? data['items'];
      if (items is List<dynamic>) {
        return items;
      }
    }
    return const [];
  }

  @override
  Future<Map<String, dynamic>> getReturnById(String id) async {
    final response = await dio.get('/api/v1/returns/$id');
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<void> approveReturn(String id, {String? internalNotes}) async {
    await dio.post(
      '/api/v1/returns/$id/approve',
      data: internalNotes != null ? {'internalNotes': internalNotes} : {},
    );
  }

  @override
  Future<void> rejectReturn(String id, String reason) async {
    await dio.post(
      '/api/v1/returns/$id/reject',
      data: {'reason': reason},
    );
  }

  @override
  Future<void> receiveReturn(String id, {String? trackingNumber}) async {
    await dio.post(
      '/api/v1/returns/$id/receive',
      data: trackingNumber != null ? {'trackingNumber': trackingNumber} : {},
    );
  }

  @override
  Future<void> initiateRefund(String id, double amount, int methodValue) async {
    await dio.post(
      '/api/v1/returns/$id/refund/initiate',
      data: {
        'amount': amount,
        'method': methodValue,
      },
    );
  }

  @override
  Future<void> completeRefund(String id) async {
    await dio.post('/api/v1/returns/$id/refund/complete', data: {});
  }
}
