import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../analytics/data/models/paged_result_model.dart';
import '../../../merchant_support/data/models/support_ticket_models.dart';

abstract class CustomerSupportRemoteDataSource {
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

class CustomerSupportRemoteDataSourceImpl implements CustomerSupportRemoteDataSource {
  final Dio _dio;

  CustomerSupportRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<PagedResult<SupportTicketSummaryModel>> getMyTickets({int page = 1, int pageSize = 20}) async {
    final response = await _dio.get(
      '/api/v1/support-tickets/my',
      queryParameters: {'page': page, 'pageSize': pageSize},
    );
    return PagedResult<SupportTicketSummaryModel>.fromJson(
      response.data as Map<String, dynamic>,
      SupportTicketSummaryModel.fromJson,
    );
  }

  @override
  Future<SupportTicketDetailModel> getMyTicketById(String ticketId) async {
    final response = await _dio.get('/api/v1/support-tickets/my/$ticketId');
    return SupportTicketDetailModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<SupportTicketSummaryModel> createTicket({
    required String subject,
    required String description,
    required int category,
    String? orderId,
  }) async {
    final response = await _dio.post(
      '/api/v1/support-tickets',
      data: {
        'subject': subject,
        'description': description,
        'category': category,
        if (orderId != null && orderId.isNotEmpty) 'orderId': orderId,
      },
    );
    return SupportTicketSummaryModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<SupportTicketMessageModel> addReply(String ticketId, String body) async {
    final response = await _dio.post(
      '/api/v1/support-tickets/my/$ticketId/replies',
      data: {'body': body},
    );
    return SupportTicketMessageModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<SupportTicketAttachmentModel> uploadAttachment(
    String ticketId,
    List<int> bytes,
    String fileName,
    String contentType, {
    String? messageId,
  }) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: fileName, contentType: DioMediaType.parse(contentType)),
      if (messageId != null) 'messageId': messageId,
    });
    final response = await _dio.post(
      '/api/v1/support-tickets/$ticketId/attachments',
      data: formData,
    );
    return SupportTicketAttachmentModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Uint8List> downloadAttachment(String ticketId, String attachmentId) async {
    final response = await _dio.get<List<int>>(
      '/api/v1/support-tickets/$ticketId/attachments/$attachmentId',
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data ?? const []);
  }
}
