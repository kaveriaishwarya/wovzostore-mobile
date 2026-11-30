import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/di/injection.dart';
import '../../data/models/support_ticket_models.dart';
import '../bloc/merchant_support_list_cubit.dart';
import '../bloc/merchant_support_list_state.dart';

class MerchantSupportListScreen extends StatefulWidget {
  final MerchantSupportListCubit? cubit;
  final void Function(String ticketId)? onTicketTap;

  const MerchantSupportListScreen({
    super.key,
    this.cubit,
    this.onTicketTap,
  });

  @override
  State<MerchantSupportListScreen> createState() =>
      _MerchantSupportListScreenState();
}

class _MerchantSupportListScreenState extends State<MerchantSupportListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  MerchantSupportListCubit get _cubit =>
      widget.cubit ?? sl<MerchantSupportListCubit>();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _cubit.loadTickets();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _cubit.loadMore();
    }
  }

  Color _statusColor(SupportTicketStatus status) {
    switch (status) {
      case SupportTicketStatus.open:
        return Colors.blue;
      case SupportTicketStatus.inProgress:
        return Colors.orange;
      case SupportTicketStatus.waitingForCustomer:
        return Colors.purple;
      case SupportTicketStatus.resolved:
        return Colors.green;
      case SupportTicketStatus.closed:
        return Colors.grey;
    }
  }

  Color _priorityColor(SupportTicketPriority priority) {
    switch (priority) {
      case SupportTicketPriority.low:
        return Colors.grey;
      case SupportTicketPriority.normal:
        return Colors.blueGrey;
      case SupportTicketPriority.high:
        return Colors.deepOrange;
      case SupportTicketPriority.urgent:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = _cubit;
    return BlocProvider<MerchantSupportListCubit>.value(
      value: cubit,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Support Centre'),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('support_search_field'),
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search ticket #, subject, customer...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  cubit.loadTickets(searchQuery: '');
                                  setState(() {});
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        isDense: true,
                      ),
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (val) => cubit.loadTickets(searchQuery: val),
                    ),
                  ),
                  const SizedBox(width: 8),
                  BlocBuilder<MerchantSupportListCubit,
                      MerchantSupportListState>(
                    buildWhen: (p, c) => p.priorityFilter != c.priorityFilter,
                    builder: (context, state) {
                      return PopupMenuButton<SupportTicketPriority?>(
                        key: const Key('support_priority_filter'),
                        tooltip: 'Filter by Priority',
                        icon: Icon(
                          Icons.filter_list,
                          color: state.priorityFilter != null
                              ? Theme.of(context).colorScheme.primary
                              : null,
                        ),
                        onSelected: (priority) {
                          if (priority == null) {
                            cubit.loadTickets(clearPriorityFilter: true);
                          } else {
                            cubit.loadTickets(priorityFilter: priority);
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem<SupportTicketPriority?>(
                            value: null,
                            child: Text('All Priorities'),
                          ),
                          ...SupportTicketPriority.values.map(
                            (p) => PopupMenuItem<SupportTicketPriority?>(
                              value: p,
                              child: Text(p.label),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            BlocBuilder<MerchantSupportListCubit, MerchantSupportListState>(
              buildWhen: (p, c) => p.statusFilter != c.statusFilter,
              builder: (context, state) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: state.statusFilter == null,
                        onSelected: (_) =>
                            cubit.loadTickets(clearStatusFilter: true),
                      ),
                      const SizedBox(width: 8),
                      ...SupportTicketStatus.values.map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(s.label),
                            selected: state.statusFilter == s,
                            onSelected: (_) => cubit.loadTickets(statusFilter: s),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            Expanded(
              child: BlocBuilder<MerchantSupportListCubit,
                  MerchantSupportListState>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.isError && state.tickets.isEmpty) {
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
                              state.errorMessage ??
                                  'Failed to load support tickets.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => cubit.loadTickets(),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (state.tickets.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: () => cubit.loadTickets(),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.5,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.support_agent_outlined,
                                      size: 56, color: Colors.grey.shade400),
                                  const SizedBox(height: 12),
                                  Text(
                                    'No support tickets found',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(color: Colors.grey.shade600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () => cubit.loadTickets(),
                    child: ListView.separated(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(12),
                      itemCount:
                          state.tickets.length + (state.hasNextPage ? 1 : 0),
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        if (index >= state.tickets.length) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Center(
                              child: state.isLoadingMore
                                  ? const CircularProgressIndicator()
                                  : OutlinedButton(
                                      onPressed: () => cubit.loadMore(),
                                      child: const Text('Load more'),
                                    ),
                            ),
                          );
                        }

                        final ticket = state.tickets[index];
                        final updatedAt =
                            ticket.updatedAtUtc ?? ticket.createdAtUtc;
                        return Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              if (widget.onTicketTap != null) {
                                widget.onTicketTap!(ticket.id);
                              } else {
                                context.push('/business/support/${ticket.id}');
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        ticket.ticketNumber,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          _Badge(
                                            label: ticket.priority.label,
                                            color:
                                                _priorityColor(ticket.priority),
                                          ),
                                          const SizedBox(width: 6),
                                          _Badge(
                                            label: ticket.status.label,
                                            color: _statusColor(ticket.status),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    ticket.subject,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${ticket.customerName} • ${ticket.category.label}',
                                    style: TextStyle(
                                      color: Colors.grey.shade700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Assigned: ${ticket.assignedToName?.isNotEmpty == true ? ticket.assignedToName! : 'Unassigned'}',
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 12,
                                        ),
                                      ),
                                      Text(
                                        DateFormat('dd MMM, hh:mm a')
                                            .format(updatedAt.toLocal()),
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
