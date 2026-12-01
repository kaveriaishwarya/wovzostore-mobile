import 'dart:typed_data';
import '../../../analytics/data/models/paged_result_model.dart';
import '../../../merchant_support/data/models/support_ticket_models.dart';

abstract class CustomerSupportRepository {
  Future<PagedResult<SupportTicketSummaryModel>> getMyTickets({int page = 1, int pageSize = 20});
  Future<SupportTicketDetailModel> getMyTicketById(String ticketId);
  Future<SupportTicketSummaryModel> createTicket({
    required String subject,
    required String description,
    required int category,
    String? orderId,
  });
  Future<SupportTicketMessageModel> addReply(String ticketId, String body);
  Future<SupportTicketAttachmentModel> uploadAttachment(
    String ticketId,
    List<int> bytes,
    String fileName,
    String contentType, {
    String? messageId,
  });
  Future<Uint8List> downloadAttachment(String ticketId, String attachmentId);
}
