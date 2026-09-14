import '../../data/models/return_request_model.dart';
import '../../../merchant_orders/data/models/return_summary_model.dart';

abstract class MerchantReturnRepository {
  Future<List<ReturnSummaryModel>> getReturns();
  Future<ReturnRequestModel> getReturnById(String id);
  Future<void> approveReturn(String id, {String? internalNotes});
  Future<void> rejectReturn(String id, String reason);
  Future<void> receiveReturn(String id, {String? trackingNumber});
  Future<void> initiateRefund(String id, double amount, RefundMethod method);
  Future<void> completeRefund(String id);
}
