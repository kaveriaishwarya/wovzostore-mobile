import 'dart:typed_data';
import '../../../analytics/data/models/paged_result_model.dart';
import '../../data/models/support_ticket_models.dart';

abstract class MerchantSupportRepository {
  Future<PagedResult<SupportTicketSummaryModel>> getAdminTickets({
    int page = 1,
    int pageSize = 20,
    int? status,
    int? category,
    int? priority,
    String? search,
  });

  Future<SupportTicketDetailModel> getAdminTicketById(String ticketId);

  Future<SupportTicketMessageModel> addAdminReply(
    String ticketId,
    String body, {
    bool isInternal = false,
  });

  Future<SupportTicketSummaryModel> updateStatus(String ticketId, int status);

  Future<SupportTicketSummaryModel> assignTicket(
    String ticketId, {
    String? assignedToUserId,
    String? assignedToName,
  });

  Future<SupportTicketAttachmentModel> uploadAttachment(
    String ticketId,
    List<int> bytes,
    String fileName,
    String contentType, {
    String? messageId,
  });

  Future<Uint8List> downloadAttachment(String ticketId, String attachmentId);
}
