import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../merchant_support/data/models/support_ticket_models.dart';
import '../bloc/customer_support_cubit.dart';
import '../bloc/customer_support_state.dart';

class CustomerSupportListScreen extends StatefulWidget {
  const CustomerSupportListScreen({super.key});

  @override
  State<CustomerSupportListScreen> createState() => _CustomerSupportListScreenState();
}

class _CustomerSupportListScreenState extends State<CustomerSupportListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CustomerSupportCubit>().loadTickets();
  }

  Future<void> _openCreateTicketDialog() async {
    final formKey = GlobalKey<FormState>();
    final subjectCtrl = TextEditingController();
    final descriptionCtrl = TextEditingController();
    SupportTicketCategory category = SupportTicketCategory.orderIssue;

    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Create Support Ticket',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<SupportTicketCategory>(
                    initialValue: category,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: SupportTicketCategory.values
                        .map((c) => DropdownMenuItem(value: c, child: Text(c.label)))
                        .toList(),
                    onChanged: (val) => setModalState(() => category = val ?? SupportTicketCategory.other),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: subjectCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Subject',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().length < 3) ? 'Enter a subject (min 3 chars)' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: descriptionCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().length < 5) ? 'Enter a description (min 5 chars)' : null,
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      final ok = await context.read<CustomerSupportCubit>().createTicket(
                            subject: subjectCtrl.text.trim(),
                            description: descriptionCtrl.text.trim(),
                            category: category.value,
                          );
                      if (ctx.mounted && ok) {
                        Navigator.of(ctx).pop(true);
                      }
                    },
                    child: const Text('Submit Ticket'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (created == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Support ticket created.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Support Centre'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateTicketDialog,
        icon: const Icon(Icons.add_comment_outlined),
        label: const Text('New Ticket'),
      ),
      body: BlocBuilder<CustomerSupportCubit, CustomerSupportState>(
        builder: (context, state) {
          if (state.status == CustomerSupportStatus.loading && state.tickets.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == CustomerSupportStatus.error && state.tickets.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 12),
                    Text(state.errorMessage ?? 'Failed to load support tickets.', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => context.read<CustomerSupportCubit>().loadTickets(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state.tickets.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.support_agent_outlined, size: 64, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    const Text('No support tickets yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                      'Need help with an order, payment, or return? Create a ticket.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _openCreateTicketDialog,
                      icon: const Icon(Icons.add),
                      label: const Text('Create Ticket'),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<CustomerSupportCubit>().loadTickets(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: state.tickets.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final ticket = state.tickets[index];
                return Card(
                  child: ListTile(
                    onTap: () async {
                      final cubit = context.read<CustomerSupportCubit>();
                      await context.push('/support/${ticket.id}');
                      if (mounted) cubit.loadTickets();
                    },
                    title: Text(ticket.subject, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      '${ticket.ticketNumber} • ${ticket.category.label}',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                    trailing: Chip(
                      label: Text(ticket.status.label, style: const TextStyle(fontSize: 12)),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
