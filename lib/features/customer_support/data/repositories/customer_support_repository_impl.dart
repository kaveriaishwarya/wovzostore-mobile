import 'dart:typed_data';
import '../../../analytics/data/models/paged_result_model.dart';
import '../../../merchant_support/data/models/support_ticket_models.dart';
import '../../domain/repositories/customer_support_repository.dart';
import '../datasources/customer_support_remote_datasource.dart';

class CustomerSupportRepositoryImpl implements CustomerSupportRepository {
  final CustomerSupportRemoteDataSource _remoteDataSource;

  CustomerSupportRepositoryImpl({required CustomerSupportRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Future<PagedResult<SupportTicketSummaryModel>> getMyTickets({int page = 1, int pageSize = 20}) =>
      _remoteDataSource.getMyTickets(page: page, pageSize: pageSize);

  @override
  Future<SupportTicketDetailModel> getMyTicketById(String ticketId) =>
      _remoteDataSource.getMyTicketById(ticketId);

  @override
  Future<SupportTicketSummaryModel> createTicket({
    required String subject,
    required String description,
    required int category,
    String? orderId,
  }) =>
      _remoteDataSource.createTicket(
        subject: subject,
        description: description,
        category: category,
        orderId: orderId,
      );

  @override
  Future<SupportTicketMessageModel> addReply(String ticketId, String body) =>
      _remoteDataSource.addReply(ticketId, body);

  @override
  Future<SupportTicketAttachmentModel> uploadAttachment(
    String ticketId,
    List<int> bytes,
    String fileName,
    String contentType, {
    String? messageId,
  }) =>
      _remoteDataSource.uploadAttachment(
        ticketId,
        bytes,
        fileName,
        contentType,
        messageId: messageId,
      );

  @override
  Future<Uint8List> downloadAttachment(String ticketId, String attachmentId) =>
      _remoteDataSource.downloadAttachment(ticketId, attachmentId);
}
