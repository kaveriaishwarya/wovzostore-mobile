import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../merchant_support/data/models/support_ticket_models.dart';
import '../bloc/customer_support_cubit.dart';
import '../bloc/customer_support_state.dart';

class CustomerSupportDetailScreen extends StatefulWidget {
  final String ticketId;

  const CustomerSupportDetailScreen({super.key, required this.ticketId});

  @override
  State<CustomerSupportDetailScreen> createState() => _CustomerSupportDetailScreenState();
}

class _CustomerSupportDetailScreenState extends State<CustomerSupportDetailScreen> {
  final TextEditingController _replyCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<CustomerSupportCubit>().loadTicketDetail(widget.ticketId);
  }

  @override
  void dispose() {
    _replyCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendReply() async {
    final text = _replyCtrl.text.trim();
    if (text.isEmpty) return;
    final ok = await context.read<CustomerSupportCubit>().addReply(widget.ticketId, text);
    if (!mounted) return;
    if (ok) {
      _replyCtrl.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.read<CustomerSupportCubit>().state.errorMessage ?? 'Failed to send reply.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _pickAndUploadAttachment() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;

    final bytes = await picked.readAsBytes();
    final contentType = SupportTicketAttachmentModel.inferContentType(picked.name);
    if (!mounted) return;
    final ok = await context.read<CustomerSupportCubit>().uploadAttachment(
          widget.ticketId,
          bytes: bytes,
          fileName: picked.name,
          contentType: contentType,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? 'Attachment uploaded.'
            : (context.read<CustomerSupportCubit>().state.errorMessage ?? 'Attachment upload failed.')),
        backgroundColor: ok ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ticket Details'),
      ),
      body: BlocBuilder<CustomerSupportCubit, CustomerSupportState>(
        builder: (context, state) {
          if (state.status == CustomerSupportStatus.loading && state.selectedTicket == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final ticket = state.selectedTicket;
          if (state.status == CustomerSupportStatus.error && ticket == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 12),
                    Text(state.errorMessage ?? 'Failed to load ticket.', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => context.read<CustomerSupportCubit>().loadTicketDetail(widget.ticketId),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (ticket == null) {
            return const Center(child: Text('Ticket not found.'));
          }

          // Customers must NEVER see merchant-only internal messages
          final visibleMessages = ticket.messages.where((m) => !m.isInternal).toList();
          final isClosed = ticket.status == SupportTicketStatus.closed;

          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => context.read<CustomerSupportCubit>().loadTicketDetail(widget.ticketId),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(ticket.ticketNumber, style: TextStyle(color: Colors.grey.shade600)),
                                  Chip(label: Text(ticket.status.label)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(ticket.subject, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(ticket.category.label, style: TextStyle(color: Colors.blue.shade700, fontSize: 13)),
                              const SizedBox(height: 10),
                              Text(ticket.description),
                            ],
                          ),
                        ),
                      ),
                      if (ticket.attachments.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Attachments', style: TextStyle(fontWeight: FontWeight.bold)),
                                const Divider(),
                                ...ticket.attachments.map(
                                  (a) => ListTile(
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    leading: const Icon(Icons.attach_file),
                                    title: Text(a.fileName),
                                    subtitle: Text(a.formattedSize),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      const Text('Conversation', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      if (visibleMessages.isEmpty)
                        const Text('No replies yet.')
                      else
                        ...visibleMessages.map((msg) {
                          final isCustomer = msg.senderType == SupportMessageSenderType.customer;
                          return Align(
                            alignment: isCustomer ? Alignment.centerRight : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              constraints: const BoxConstraints(maxWidth: 320),
                              decoration: BoxDecoration(
                                color: isCustomer ? Colors.blue.shade50 : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    msg.senderName,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(msg.body),
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),
              if (!isClosed)
                SafeArea(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      border: Border(top: BorderSide(color: Colors.grey.shade300)),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Attach image',
                          icon: const Icon(Icons.attach_file),
                          onPressed: state.status == CustomerSupportStatus.submitting
                              ? null
                              : _pickAndUploadAttachment,
                        ),
                        Expanded(
                          child: TextField(
                            controller: _replyCtrl,
                            decoration: const InputDecoration(
                              hintText: 'Write a reply...',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: 'Send reply',
                          icon: const Icon(Icons.send, color: Color(0xFF2563EB)),
                          onPressed: state.status == CustomerSupportStatus.submitting ? null : _sendReply,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
