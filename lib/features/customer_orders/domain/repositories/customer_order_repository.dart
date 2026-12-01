abstract class CustomerOrderRepository {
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
