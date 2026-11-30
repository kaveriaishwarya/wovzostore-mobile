import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../../core/network/api_exception.dart';
import '../../../analytics/data/models/paged_result_model.dart';
import '../../domain/repositories/merchant_support_repository.dart';
import '../datasources/merchant_support_remote_datasource.dart';
import '../models/support_ticket_models.dart';

class MerchantSupportRepositoryImpl implements MerchantSupportRepository {
  final MerchantSupportRemoteDataSource _remoteDataSource;

  MerchantSupportRepositoryImpl({
    required MerchantSupportRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiUnknownException(message: e.toString());
    }
  }

  @override
  Future<PagedResult<SupportTicketSummaryModel>> getAdminTickets({
    int page = 1,
    int pageSize = 20,
    int? status,
    int? category,
    int? priority,
    String? search,
  }) =>
      _guard(() => _remoteDataSource.getAdminTickets(
            page: page,
            pageSize: pageSize,
            status: status,
            category: category,
            priority: priority,
            search: search,
          ));

  @override
  Future<SupportTicketDetailModel> getAdminTicketById(String ticketId) =>
      _guard(() => _remoteDataSource.getAdminTicketById(ticketId));

  @override
  Future<SupportTicketMessageModel> addAdminReply(
    String ticketId,
    String body, {
    bool isInternal = false,
  }) =>
      _guard(() => _remoteDataSource.addAdminReply(
            ticketId,
            body,
            isInternal: isInternal,
          ));

  @override
  Future<SupportTicketSummaryModel> updateStatus(String ticketId, int status) =>
      _guard(() => _remoteDataSource.updateStatus(ticketId, status));

  @override
  Future<SupportTicketSummaryModel> assignTicket(
    String ticketId, {
    String? assignedToUserId,
    String? assignedToName,
  }) =>
      _guard(() => _remoteDataSource.assignTicket(
            ticketId,
            assignedToUserId: assignedToUserId,
            assignedToName: assignedToName,
          ));

  @override
  Future<SupportTicketAttachmentModel> uploadAttachment(
    String ticketId,
    List<int> bytes,
    String fileName,
    String contentType, {
    String? messageId,
  }) =>
      _guard(() => _remoteDataSource.uploadAttachment(
            ticketId,
            bytes,
            fileName,
            contentType,
            messageId: messageId,
          ));

  @override
  Future<Uint8List> downloadAttachment(String ticketId, String attachmentId) =>
      _guard(() => _remoteDataSource.downloadAttachment(ticketId, attachmentId));
}
