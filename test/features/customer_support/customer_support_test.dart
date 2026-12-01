import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wovzo_mobile/features/analytics/data/models/paged_result_model.dart';
import 'package:wovzo_mobile/features/customer_support/domain/repositories/customer_support_repository.dart';
import 'package:wovzo_mobile/features/customer_support/presentation/bloc/customer_support_cubit.dart';
import 'package:wovzo_mobile/features/customer_support/presentation/screens/customer_support_detail_screen.dart';
import 'package:wovzo_mobile/features/customer_support/presentation/screens/customer_support_list_screen.dart';
import 'package:wovzo_mobile/features/merchant_support/data/models/support_ticket_models.dart';

class _FakeCustomerSupportRepository implements CustomerSupportRepository {
  List<SupportTicketSummaryModel> tickets;
  SupportTicketDetailModel detail;

  _FakeCustomerSupportRepository({required this.tickets, required this.detail});

  @override
  Future<PagedResult<SupportTicketSummaryModel>> getMyTickets({int page = 1, int pageSize = 20}) async =>
      PagedResult(
        data: tickets,
        pageNumber: page,
        pageSize: pageSize,
        totalCount: tickets.length,
        totalPages: 1,
        hasPreviousPage: false,
        hasNextPage: false,
      );

  @override
  Future<SupportTicketDetailModel> getMyTicketById(String ticketId) async => detail;

  @override
  Future<SupportTicketSummaryModel> createTicket({
    required String subject,
    required String description,
    required int category,
    String? orderId,
  }) async {
    final created = SupportTicketSummaryModel(
      id: 't2',
      ticketNumber: 'TKT-002',
      storeId: 's1',
      customerId: 'c1',
      customerName: 'Customer',
      subject: subject,
      category: SupportTicketCategory.fromValue(category),
      priority: SupportTicketPriority.normal,
      status: SupportTicketStatus.open,
      createdAtUtc: DateTime.utc(2026, 12, 1),
    );
    tickets = [created, ...tickets];
    return created;
  }

  @override
  Future<SupportTicketMessageModel> addReply(String ticketId, String body) async {
    final msg = SupportTicketMessageModel(
      id: 'm3',
      supportTicketId: ticketId,
      senderUserId: 'c1',
      senderName: 'Customer',
      senderType: SupportMessageSenderType.customer,
      body: body,
      isInternal: false,
      createdAtUtc: DateTime.utc(2026, 12, 1),
    );
    detail = SupportTicketDetailModel(
      id: detail.id,
      ticketNumber: detail.ticketNumber,
      storeId: detail.storeId,
      customerId: detail.customerId,
      customerName: detail.customerName,
      subject: detail.subject,
      description: detail.description,
      category: detail.category,
      priority: detail.priority,
      status: detail.status,
      createdAtUtc: detail.createdAtUtc,
      messages: [...detail.messages, msg],
      attachments: detail.attachments,
    );
    return msg;
  }

  @override
  Future<SupportTicketAttachmentModel> uploadAttachment(
    String ticketId,
    List<int> bytes,
    String fileName,
    String contentType, {
    String? messageId,
  }) async =>
      SupportTicketAttachmentModel(
        id: 'att1',
        supportTicketId: ticketId,
        fileName: fileName,
        contentType: contentType,
        fileSizeBytes: bytes.length,
        downloadUrl: '/att1',
        createdAtUtc: DateTime.utc(2026, 12, 1),
      );

  @override
  Future<Uint8List> downloadAttachment(String ticketId, String attachmentId) async => Uint8List(0);
}

void main() {
  test('CustomerSupportCubit validates attachments against size and extension limits', () {
    expect(CustomerSupportCubit.validateAttachment('photo.jpg', 1024), isNull);
    expect(CustomerSupportCubit.validateAttachment('script.exe', 1024), isNotNull);
    expect(CustomerSupportCubit.validateAttachment('huge.png', 6 * 1024 * 1024), isNotNull);
  });

  testWidgets('CustomerSupportListScreen shows empty state when no tickets exist', (tester) async {
    final repo = _FakeCustomerSupportRepository(
      tickets: [],
      detail: SupportTicketDetailModel(
        id: 't1',
        ticketNumber: 'TKT-001',
        storeId: 's1',
        customerId: 'c1',
        customerName: 'Customer',
        subject: 'Help',
        description: 'Need help',
        category: SupportTicketCategory.orderIssue,
        priority: SupportTicketPriority.normal,
        status: SupportTicketStatus.open,
        createdAtUtc: DateTime.utc(2026, 12, 1),
        messages: const [],
        attachments: const [],
      ),
    );
    final cubit = CustomerSupportCubit(repository: repo);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const CustomerSupportListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No support tickets yet'), findsOneWidget);
  });

  testWidgets('CustomerSupportDetailScreen hides internal merchant notes and sends replies',
      (tester) async {
    final repo = _FakeCustomerSupportRepository(
      tickets: [],
      detail: SupportTicketDetailModel(
        id: 't1',
        ticketNumber: 'TKT-001',
        storeId: 's1',
        customerId: 'c1',
        customerName: 'Customer',
        subject: 'Delivery delay',
        description: 'Order has not arrived yet.',
        category: SupportTicketCategory.deliveryIssue,
        priority: SupportTicketPriority.normal,
        status: SupportTicketStatus.open,
        createdAtUtc: DateTime.utc(2026, 12, 1),
        messages: [
          SupportTicketMessageModel(
            id: 'm1',
            supportTicketId: 't1',
            senderUserId: 's1',
            senderName: 'Support Agent',
            senderType: SupportMessageSenderType.admin,
            body: 'We are checking with courier.',
            isInternal: false,
            createdAtUtc: DateTime.utc(2026, 12, 1),
          ),
          SupportTicketMessageModel(
            id: 'm2',
            supportTicketId: 't1',
            senderUserId: 's1',
            senderName: 'Support Agent',
            senderType: SupportMessageSenderType.admin,
            body: 'SECRET INTERNAL NOTE',
            isInternal: true,
            createdAtUtc: DateTime.utc(2026, 12, 1),
          ),
        ],
        attachments: const [],
      ),
    );
    final cubit = CustomerSupportCubit(repository: repo);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const CustomerSupportDetailScreen(ticketId: 't1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('We are checking with courier.'), findsOneWidget);
    expect(find.text('SECRET INTERNAL NOTE'), findsNothing);

    await tester.enterText(find.byType(TextField), 'Please update me today.');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(find.text('Please update me today.'), findsOneWidget);
  });
}
