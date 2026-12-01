import '../../domain/repositories/customer_order_repository.dart';
import '../datasources/customer_order_remote_datasource.dart';

class CustomerOrderRepositoryImpl implements CustomerOrderRepository {
  final CustomerOrderRemoteDataSource _remoteDataSource;

  CustomerOrderRepositoryImpl({required CustomerOrderRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Future<Map<String, dynamic>> getOrderDetail(String orderId) =>
      _remoteDataSource.getOrderDetail(orderId);

  @override
  Future<List<Map<String, dynamic>>> getOrderShipments(String orderId) =>
      _remoteDataSource.getOrderShipments(orderId);

  @override
  Future<List<Map<String, dynamic>>> getOrderReturns(String orderId) =>
      _remoteDataSource.getOrderReturns(orderId);

  @override
  Future<Map<String, dynamic>> cancelOrder(String orderId, String reason) =>
      _remoteDataSource.cancelOrder(orderId, reason);

  @override
  Future<Map<String, dynamic>> requestReturn(
    String orderId, {
    required String reason,
    int type = 1,
    int returnWindowDays = 7,
  }) =>
      _remoteDataSource.requestReturn(
        orderId,
        reason: reason,
        type: type,
        returnWindowDays: returnWindowDays,
      );

  @override
  Future<Map<String, dynamic>> cancelReturn(String returnId) =>
      _remoteDataSource.cancelReturn(returnId);

  @override
  Future<String> getInvoiceHtml(String orderId) =>
      _remoteDataSource.getInvoiceHtml(orderId);
}
