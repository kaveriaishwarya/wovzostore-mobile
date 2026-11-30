import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:wovzo_mobile/core/network/api_exception.dart';
import 'package:wovzo_mobile/features/analytics/data/models/paged_result_model.dart';
import 'package:wovzo_mobile/features/merchant_support/data/models/support_ticket_models.dart';
import 'package:wovzo_mobile/features/merchant_support/domain/repositories/merchant_support_repository.dart';
import 'package:wovzo_mobile/features/merchant_support/presentation/bloc/merchant_support_detail_cubit.dart';
import 'package:wovzo_mobile/features/merchant_support/presentation/bloc/merchant_support_detail_state.dart';
import 'package:wovzo_mobile/features/merchant_support/presentation/bloc/merchant_support_list_cubit.dart';
import 'package:wovzo_mobile/features/merchant_support/presentation/bloc/merchant_support_list_state.dart';

class FakeMerchantSupportRepository implements MerchantSupportRepository {
  bool shouldThrow = false;
  bool hasNextPageForPage1 = false;

  int? lastStatusFilter;
  int? lastPriorityFilter;
  String? lastSearch;

  SupportTicketDetailModel detail = SupportTicketDetailModel(
    id: 't1',
    storeId: 's1',
    ticketNumber: 'TKT-1001',
    customerId: 'c1',
    customerName: 'Asha Buyer',
    category: SupportTicketCategory.orderIssue,
    priority: SupportTicketPriority.high,
    status: SupportTicketStatus.open,
    subject: 'Missing item in order',
    description: 'One item was missing from the box.',
    createdAtUtc: DateTime.utc(2026, 11, 30, 10, 0),
    messages: [
      SupportTicketMessageModel(
        id: 'm1',
        supportTicketId: 't1',
        senderUserId: 'c1',
        senderName: 'Asha Buyer',
        senderType: SupportMessageSenderType.customer,
        body: 'Please help!',
        isInternal: false,
        createdAtUtc: DateTime.utc(2026, 11, 30, 10, 5),
      ),
    ],
    attachments: [],
  );

  @override
  Future<PagedResult<SupportTicketSummaryModel>> getAdminTickets({
    int page = 1,
    int pageSize = 20,
    int? status,
    int? category,
    int? priority,
    String? search,
  }) async {
    if (shouldThrow) throw const ApiNetworkException(message: 'Network error');
    lastStatusFilter = status;
    lastPriorityFilter = priority;
    lastSearch = search;

    if (page == 2) {
      return PagedResult<SupportTicketSummaryModel>(
        data: [
          SupportTicketSummaryModel(
            id: 't2',
            storeId: 's1',
            ticketNumber: 'TKT-1002',
            customerId: 'c2',
            customerName: 'Ravi Kumar',
            category: SupportTicketCategory.deliveryIssue,
            priority: SupportTicketPriority.normal,
            status: SupportTicketStatus.inProgress,
            subject: 'Late delivery',
            createdAtUtc: DateTime.utc(2026, 11, 29, 9, 0),
          ),
        ],
        pageNumber: 2,
        pageSize: pageSize,
        totalCount: 2,
        totalPages: 2,
        hasPreviousPage: true,
        hasNextPage: false,
      );
    }

    return PagedResult<SupportTicketSummaryModel>(
      data: [detail],
      pageNumber: 1,
      pageSize: pageSize,
      totalCount: hasNextPageForPage1 ? 2 : 1,
      totalPages: hasNextPageForPage1 ? 2 : 1,
      hasPreviousPage: false,
      hasNextPage: hasNextPageForPage1,
    );
  }

  @override
  Future<SupportTicketDetailModel> getAdminTicketById(String ticketId) async {
    if (shouldThrow) throw const ApiNetworkException(message: 'Network error');
    return detail;
  }

  @override
  Future<SupportTicketMessageModel> addAdminReply(
    String ticketId,
    String body, {
    bool isInternal = false,
  }) async {
    final msg = SupportTicketMessageModel(
      id: 'm_${detail.messages.length + 1}',
      supportTicketId: ticketId,
      senderUserId: 'staff1',
      senderName: 'Admin',
      senderType: SupportMessageSenderType.admin,
      body: body,
      isInternal: isInternal,
      createdAtUtc: DateTime.now().toUtc(),
    );
    detail = SupportTicketDetailModel(
      id: detail.id,
      storeId: detail.storeId,
      ticketNumber: detail.ticketNumber,
      customerId: detail.customerId,
      customerName: detail.customerName,
      category: detail.category,
      priority: detail.priority,
      status: detail.status,
      subject: detail.subject,
      assignedToUserId: detail.assignedToUserId,
      assignedToName: detail.assignedToName,
      createdAtUtc: detail.createdAtUtc,
      description: detail.description,
      messages: [...detail.messages, msg],
      attachments: detail.attachments,
    );
    return msg;
  }

  @override
  Future<SupportTicketSummaryModel> updateStatus(String ticketId, int status) async {
    final nextStatus = SupportTicketStatus.fromValue(status);
    detail = SupportTicketDetailModel(
      id: detail.id,
      storeId: detail.storeId,
      ticketNumber: detail.ticketNumber,
      customerId: detail.customerId,
      customerName: detail.customerName,
      category: detail.category,
      priority: detail.priority,
      status: nextStatus,
      subject: detail.subject,
      assignedToUserId: detail.assignedToUserId,
      assignedToName: detail.assignedToName,
      createdAtUtc: detail.createdAtUtc,
      description: detail.description,
      messages: detail.messages,
      attachments: detail.attachments,
    );
    return detail;
  }

  @override
  Future<SupportTicketSummaryModel> assignTicket(
    String ticketId, {
    String? assignedToUserId,
    String? assignedToName,
  }) async {
    detail = SupportTicketDetailModel(
      id: detail.id,
      storeId: detail.storeId,
      ticketNumber: detail.ticketNumber,
      customerId: detail.customerId,
      customerName: detail.customerName,
      category: detail.category,
      priority: detail.priority,
      status: detail.status,
      subject: detail.subject,
      assignedToUserId: assignedToUserId,
      assignedToName: assignedToName,
      createdAtUtc: detail.createdAtUtc,
      description: detail.description,
      messages: detail.messages,
      attachments: detail.attachments,
    );
    return detail;
  }

  @override
  Future<SupportTicketAttachmentModel> uploadAttachment(
    String ticketId,
    List<int> bytes,
    String fileName,
    String contentType, {
    String? messageId,
  }) async {
    final att = SupportTicketAttachmentModel(
      id: 'att_${detail.attachments.length + 1}',
      supportTicketId: ticketId,
      fileName: fileName,
      contentType: contentType,
      fileSizeBytes: bytes.length,
      downloadUrl: '/api/v1/support-tickets/$ticketId/attachments/att_1',
      createdAtUtc: DateTime.now().toUtc(),
    );
    detail = SupportTicketDetailModel(
      id: detail.id,
      storeId: detail.storeId,
      ticketNumber: detail.ticketNumber,
      customerId: detail.customerId,
      customerName: detail.customerName,
      category: detail.category,
      priority: detail.priority,
      status: detail.status,
      subject: detail.subject,
      assignedToUserId: detail.assignedToUserId,
      assignedToName: detail.assignedToName,
      createdAtUtc: detail.createdAtUtc,
      description: detail.description,
      messages: detail.messages,
      attachments: [...detail.attachments, att],
    );
    return att;
  }

  @override
  Future<Uint8List> downloadAttachment(String ticketId, String attachmentId) async {
    return Uint8List.fromList([0x25, 0x50, 0x44, 0x46]); // %PDF
  }
}

void main() {
  group('MerchantSupportListCubit Tests', () {
    late FakeMerchantSupportRepository repository;
    late MerchantSupportListCubit listCubit;

    setUp(() {
      repository = FakeMerchantSupportRepository();
      listCubit = MerchantSupportListCubit(repository: repository);
    });

    tearDown(() => listCubit.close());

    test('loadTickets loads list, supports search/filters, and handles pagination', () async {
      repository.hasNextPageForPage1 = true;
      await listCubit.loadTickets(
        statusFilter: SupportTicketStatus.open,
        priorityFilter: SupportTicketPriority.high,
        searchQuery: 'Missing',
      );

      expect(listCubit.state.status, MerchantSupportListStatus.loaded);
      expect(listCubit.state.tickets.length, 1);
      expect(repository.lastStatusFilter, 1);
      expect(repository.lastPriorityFilter, 3);
      expect(repository.lastSearch, 'Missing');

      await listCubit.loadMore();
      expect(listCubit.state.tickets.length, 2);
      expect(listCubit.state.hasNextPage, isFalse);
    });

    test('API error emits error state and retry recovers', () async {
      repository.shouldThrow = true;
      await listCubit.loadTickets();
      expect(listCubit.state.status, MerchantSupportListStatus.error);

      repository.shouldThrow = false;
      await listCubit.loadTickets();
      expect(listCubit.state.status, MerchantSupportListStatus.loaded);
    });

    test('store switching and logout clear cached ticket list', () async {
      await listCubit.syncContext(userId: 'u1', storeId: 's1');
      await listCubit.loadTickets();
      expect(listCubit.state.tickets.length, 1);

      await listCubit.syncContext(userId: 'u1', storeId: 's2');
      expect(listCubit.state.activeStoreId, 's2');

      listCubit.clear();
      expect(listCubit.state.tickets, isEmpty);
      expect(listCubit.state.activeUserId, isNull);
    });
  });

  group('MerchantSupportDetailCubit Tests', () {
    late FakeMerchantSupportRepository repository;
    late MerchantSupportDetailCubit detailCubit;

    setUp(() {
      repository = FakeMerchantSupportRepository();
      detailCubit = MerchantSupportDetailCubit(repository: repository);
    });

    tearDown(() => detailCubit.close());

    test('loads ticket, sends public reply and internal note, updates status and assignment', () async {
      await detailCubit.loadTicket('t1');
      expect(detailCubit.state.status, MerchantSupportDetailStatus.loaded);
      expect(detailCubit.state.ticket?.ticketNumber, 'TKT-1001');

      await detailCubit.sendReply('t1', 'We are checking this.', isInternal: false);
      expect(detailCubit.state.ticket?.messages.last.isInternal, isFalse);

      await detailCubit.sendReply('t1', 'Escalate to warehouse.', isInternal: true);
      expect(detailCubit.state.ticket?.messages.last.isInternal, isTrue);

      await detailCubit.updateStatus('t1', SupportTicketStatus.inProgress);
      expect(detailCubit.state.ticket?.status, SupportTicketStatus.inProgress);

      await detailCubit.assignTicket(
        't1',
        assignedToUserId: 'staff-1',
        assignedToName: 'Support Agent',
      );
      expect(detailCubit.state.ticket?.assignedToName, 'Support Agent');
    });

    test('validates, uploads, and downloads attachments', () async {
      await detailCubit.loadTicket('t1');

      // Invalid extension rejected client-side before API call
      final invalidOk = await detailCubit.uploadAttachment(
        't1',
        [1, 2, 3],
        'malware.exe',
      );
      expect(invalidOk, isFalse);
      expect(detailCubit.state.errorMessage, contains('Only PNG, JPG, JPEG, WEBP, and PDF'));

      // Valid PDF upload succeeds
      final pdfOk = await detailCubit.uploadAttachment(
        't1',
        [0x25, 0x50, 0x44, 0x46],
        'invoice.pdf',
      );
      expect(pdfOk, isTrue);
      expect(detailCubit.state.ticket?.attachments.length, 1);

      final bytes = await detailCubit.downloadAttachment(
        't1',
        detailCubit.state.ticket!.attachments.first,
      );
      expect(bytes, isNotNull);
      expect(bytes!.length, 4);
    });
  });
}
