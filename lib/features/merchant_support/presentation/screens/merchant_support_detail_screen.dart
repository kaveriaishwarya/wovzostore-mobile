import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/di/injection.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../data/models/support_ticket_models.dart';
import '../bloc/merchant_support_detail_cubit.dart';
import '../bloc/merchant_support_detail_state.dart';

class PickedSupportFile {
  final String fileName;
  final List<int> bytes;
  final String contentType;

  const PickedSupportFile({
    required this.fileName,
    required this.bytes,
    required this.contentType,
  });
}

class MerchantSupportDetailScreen extends StatefulWidget {
  final String ticketId;
  final MerchantSupportDetailCubit? cubit;
  final Future<PickedSupportFile?> Function()? onPickAttachment;

  const MerchantSupportDetailScreen({
    super.key,
    required this.ticketId,
    this.cubit,
    this.onPickAttachment,
  });

  @override
  State<MerchantSupportDetailScreen> createState() =>
      _MerchantSupportDetailScreenState();
}

class _MerchantSupportDetailScreenState
    extends State<MerchantSupportDetailScreen> {
  final TextEditingController _replyController = TextEditingController();
  bool _isInternalNote = false;

  late final MerchantSupportDetailCubit _cubit;
  bool _ownsCubit = false;

  @override
  void initState() {
    super.initState();
    if (widget.cubit != null) {
      _cubit = widget.cubit!;
    } else {
      _cubit = sl<MerchantSupportDetailCubit>();
      _ownsCubit = true;
    }
    _cubit.loadTicket(widget.ticketId);
  }

  @override
  void dispose() {
    _replyController.dispose();
    if (_ownsCubit) {
      _cubit.close();
    }
    super.dispose();
  }

  String _formatDate(DateTime utc) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(utc.toLocal());
  }

  Future<void> _handleSendReply() async {
    final text = _replyController.text.trim();
    if (text.isEmpty) return;

    final ok = await _cubit.sendReply(
      widget.ticketId,
      text,
      isInternal: _isInternalNote,
    );
    if (ok && mounted) {
      _replyController.clear();
      setState(() => _isInternalNote = false);
    }
  }

  Future<void> _handleAttachFile() async {
    PickedSupportFile? picked;
    if (widget.onPickAttachment != null) {
      picked = await widget.onPickAttachment!();
    } else {
      picked = await _promptLocalFilePath();
    }
    if (picked == null || !mounted) return;

    await _cubit.uploadAttachment(
      widget.ticketId,
      picked.bytes,
      picked.fileName,
      contentType: picked.contentType,
    );
  }

  Future<PickedSupportFile?> _promptLocalFilePath() async {
    final controller = TextEditingController();
    final path = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Attach PDF or Image'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Local file path (.pdf, .png, .jpg, .webp)',
            hintText: '/path/to/file.pdf',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Attach'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (path == null || path.isEmpty) return null;
    final file = File(path);
    if (!await file.exists()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Selected file does not exist.')),
        );
      }
      return null;
    }

    final bytes = await file.readAsBytes();
    final fileName = file.uri.pathSegments.isNotEmpty
        ? file.uri.pathSegments.last
        : 'attachment';
    return PickedSupportFile(
      fileName: fileName,
      bytes: bytes,
      contentType: SupportTicketAttachmentModel.inferContentType(fileName),
    );
  }

  Future<void> _handleDownloadAttachment(
    SupportTicketAttachmentModel attachment,
  ) async {
    final bytes = await _cubit.downloadAttachment(widget.ticketId, attachment);
    if (bytes == null || !mounted) return;

    if (attachment.isImage) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(attachment.fileName),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 360, maxWidth: 320),
            child: Image.memory(bytes, fit: BoxFit.contain),
          ),
          actions: [
            TextButton(
              onPressed: () => _saveAndShare(attachment.fileName, bytes),
              child: const Text('Save / Share'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
      return;
    }

    await _saveAndShare(attachment.fileName, bytes);
  }

  Future<void> _saveAndShare(String fileName, Uint8List bytes) async {
    try {
      final dir = await getTemporaryDirectory();
      final outFile = File('${dir.path}${Platform.pathSeparator}$fileName');
      await outFile.writeAsBytes(bytes, flush: true);
      await Share.shareXFiles([XFile(outFile.path)], text: fileName);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Downloaded $fileName (${bytes.length} bytes).')),
        );
      }
    }
  }

  Future<void> _handleAssignDialog(SupportTicketDetailModel ticket) async {
    final authUser = sl.isRegistered<AuthCubit>() ? sl<AuthCubit>().state.user : null;
    final nameController =
        TextEditingController(text: ticket.assignedToName ?? '');
    final idController =
        TextEditingController(text: ticket.assignedToUserId ?? '');

    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Assign Ticket'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (authUser != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () {
                    idController.text = authUser.userId;
                    nameController.text =
                        authUser.displayName ?? authUser.email ?? 'Staff';
                  },
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text('Assign to me'),
                ),
              ),
            TextField(
              key: const Key('assign_name_field'),
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Assignee Name'),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('assign_id_field'),
              controller: idController,
              decoration: const InputDecoration(labelText: 'Assignee User ID'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('unassign'),
            child: const Text('Unassign'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop('save'),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    final assignedName = nameController.text.trim();
    final assignedId = idController.text.trim();
    nameController.dispose();
    idController.dispose();

    if (action == 'unassign') {
      await _cubit.assignTicket(
        widget.ticketId,
        assignedToUserId: null,
        assignedToName: null,
      );
    } else if (action == 'save') {
      await _cubit.assignTicket(
        widget.ticketId,
        assignedToUserId: assignedId.isEmpty ? null : assignedId,
        assignedToName: assignedName.isEmpty ? null : assignedName,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MerchantSupportDetailCubit>.value(
      value: _cubit,
      child: BlocConsumer<MerchantSupportDetailCubit,
          MerchantSupportDetailState>(
        listener: (context, state) {
          if (state.actionMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.actionMessage!)),
            );
          } else if (state.errorMessage != null && state.ticket != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Colors.red.shade700,
              ),
            );
          }
        },
        builder: (context, state) {
          final ticket = state.ticket;

          return Scaffold(
            appBar: AppBar(
              title: Text(ticket?.ticketNumber ?? 'Ticket Details'),
              actions: [
                if (ticket != null)
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () => _cubit.loadTicket(widget.ticketId),
                  ),
              ],
            ),
            body: Builder(
              builder: (context) {
                if (state.isLoading && ticket == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.isError && ticket == null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline,
                              size: 48, color: Colors.redAccent),
                          const SizedBox(height: 12),
                          Text(
                            state.errorMessage ?? 'Failed to load ticket.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => _cubit.loadTicket(widget.ticketId),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (ticket == null) {
                  return const Center(child: Text('Ticket not found.'));
                }

                return Column(
                  children: [
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () => _cubit.loadTicket(widget.ticketId),
                        child: ListView(
                          padding: const EdgeInsets.all(12),
                          children: [
                            _buildInfoCard(ticket, state.isSubmitting),
                            const SizedBox(height: 12),
                            _buildAttachmentsCard(ticket),
                            const SizedBox(height: 12),
                            Text(
                              'Conversation (${ticket.messages.length})',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            if (ticket.messages.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Text('No replies yet.'),
                              )
                            else
                              ...ticket.messages.map(_buildMessageBubble),
                          ],
                        ),
                      ),
                    ),
                    _buildReplyComposer(state.isSubmitting),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard(SupportTicketDetailModel ticket, bool isSubmitting) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ticket.subject,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(ticket.description),
            const Divider(height: 20),
            Text('Customer: ${ticket.customerName}'),
            Text('Category: ${ticket.category.label} • Priority: ${ticket.priority.label}'),
            if (ticket.orderNumber != null && ticket.orderNumber!.isNotEmpty)
              Text('Order: ${ticket.orderNumber}'),
            Text('Created: ${_formatDate(ticket.createdAtUtc)}'),
            if (ticket.updatedAtUtc != null)
              Text('Updated: ${_formatDate(ticket.updatedAtUtc!)}'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<SupportTicketStatus>(
                    key: const Key('ticket_status_dropdown'),
                    initialValue: ticket.status,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    items: SupportTicketStatus.values
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text(s.label),
                          ),
                        )
                        .toList(),
                    onChanged: isSubmitting
                        ? null
                        : (next) {
                            if (next != null && next != ticket.status) {
                              _cubit.updateStatus(widget.ticketId, next);
                            }
                          },
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  key: const Key('assign_ticket_button'),
                  onPressed:
                      isSubmitting ? null : () => _handleAssignDialog(ticket),
                  icon: const Icon(Icons.person_outline, size: 18),
                  label: Text(
                    ticket.assignedToName?.isNotEmpty == true
                        ? ticket.assignedToName!
                        : 'Assign',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentsCard(SupportTicketDetailModel ticket) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Attachments (${ticket.attachments.length})',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  key: const Key('attach_file_button'),
                  onPressed: _handleAttachFile,
                  icon: const Icon(Icons.attach_file, size: 18),
                  label: const Text('Attach'),
                ),
              ],
            ),
            if (ticket.attachments.isEmpty)
              Text(
                'No attachments.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              )
            else
              ...ticket.attachments.map(
                (att) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    att.isPdf
                        ? Icons.picture_as_pdf_outlined
                        : Icons.image_outlined,
                  ),
                  title: Text(att.fileName),
                  subtitle: Text(att.formattedSize),
                  trailing: IconButton(
                    icon: const Icon(Icons.download_outlined),
                    onPressed: () => _handleDownloadAttachment(att),
                  ),
                  onTap: () => _handleDownloadAttachment(att),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(SupportTicketMessageModel msg) {
    final isInternal = msg.isInternal;
    final isStaff = msg.senderType == SupportMessageSenderType.admin;
    final bgColor = isInternal
        ? Colors.amber.shade50
        : isStaff
            ? Colors.blue.shade50
            : Colors.grey.shade100;
    final borderColor = isInternal
        ? Colors.amber.shade400
        : isStaff
            ? Colors.blue.shade200
            : Colors.grey.shade300;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  if (isInternal) ...[
                    Icon(Icons.lock_outline,
                        size: 14, color: Colors.amber.shade900),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    isInternal
                        ? '${msg.senderName} • Internal Note'
                        : '${msg.senderName} (${msg.senderType.label})',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: isInternal ? Colors.amber.shade900 : null,
                    ),
                  ),
                ],
              ),
              Text(
                _formatDate(msg.createdAtUtc),
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(msg.body),
        ],
      ),
    );
  }

  Widget _buildReplyComposer(bool isSubmitting) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Switch(
                key: const Key('internal_note_switch'),
                value: _isInternalNote,
                onChanged: isSubmitting
                    ? null
                    : (val) => setState(() => _isInternalNote = val),
              ),
              Text(
                _isInternalNote
                    ? 'Internal note (staff only)'
                    : 'Public reply (visible to customer)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: _isInternalNote ? Colors.amber.shade900 : null,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('support_reply_field'),
                  controller: _replyController,
                  enabled: !isSubmitting,
                  maxLines: 3,
                  minLines: 1,
                  decoration: InputDecoration(
                    hintText: _isInternalNote
                        ? 'Write an internal note...'
                        : 'Write a reply to customer...',
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                key: const Key('send_reply_button'),
                onPressed: isSubmitting ? null : _handleSendReply,
                child: isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isInternalNote ? 'Add Note' : 'Send'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
