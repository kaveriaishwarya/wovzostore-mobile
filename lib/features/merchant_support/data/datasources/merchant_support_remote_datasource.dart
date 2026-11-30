import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../analytics/data/models/paged_result_model.dart';
import '../models/support_ticket_models.dart';

abstract class MerchantSupportRemoteDataSource {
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

class MerchantSupportRemoteDataSourceImpl
    implements MerchantSupportRemoteDataSource {
  final Dio _dio;

  MerchantSupportRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<PagedResult<SupportTicketSummaryModel>> getAdminTickets({
    int page = 1,
    int pageSize = 20,
    int? status,
    int? category,
    int? priority,
    String? search,
  }) async {
    final response = await _dio.get(
      '/api/v1/support-tickets/admin',
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
        if (status != null) 'status': status,
        if (category != null) 'category': category,
        if (priority != null) 'priority': priority,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );

    return PagedResult<SupportTicketSummaryModel>.fromJson(
      response.data as Map<String, dynamic>,
      SupportTicketSummaryModel.fromJson,
    );
  }

  @override
  Future<SupportTicketDetailModel> getAdminTicketById(String ticketId) async {
    final response = await _dio.get('/api/v1/support-tickets/admin/$ticketId');
    return SupportTicketDetailModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<SupportTicketMessageModel> addAdminReply(
    String ticketId,
    String body, {
    bool isInternal = false,
  }) async {
    final response = await _dio.post(
      '/api/v1/support-tickets/admin/$ticketId/replies',
      data: {'body': body, 'isInternal': isInternal},
    );
    return SupportTicketMessageModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<SupportTicketSummaryModel> updateStatus(
    String ticketId,
    int status,
  ) async {
    final response = await _dio.patch(
      '/api/v1/support-tickets/admin/$ticketId/status',
      data: {'status': status},
    );
    return SupportTicketSummaryModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<SupportTicketSummaryModel> assignTicket(
    String ticketId, {
    String? assignedToUserId,
    String? assignedToName,
  }) async {
    final response = await _dio.patch(
      '/api/v1/support-tickets/admin/$ticketId/assign',
      data: {
        'assignedToUserId': assignedToUserId,
        'assignedToName': assignedToName,
      },
    );
    return SupportTicketSummaryModel.fromJson(
      response.data as Map<String, dynamic>,
    );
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
      'file': MultipartFile.fromBytes(
        bytes,
        filename: fileName,
        contentType: DioMediaType.parse(contentType),
      ),
      if (messageId != null && messageId.isNotEmpty) 'messageId': messageId,
    });

    final response = await _dio.post(
      '/api/v1/support-tickets/$ticketId/attachments',
      data: formData,
    );
    return SupportTicketAttachmentModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<Uint8List> downloadAttachment(
    String ticketId,
    String attachmentId,
  ) async {
    final response = await _dio.get<List<int>>(
      '/api/v1/support-tickets/$ticketId/attachments/$attachmentId',
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data ?? const []);
  }
}
