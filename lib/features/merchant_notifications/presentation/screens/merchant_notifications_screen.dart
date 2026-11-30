import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../data/models/notification_model.dart';
import '../bloc/merchant_notifications_cubit.dart';
import '../bloc/merchant_notifications_state.dart';
import '../utils/notification_navigator.dart';

class MerchantNotificationsScreen extends StatefulWidget {
  final MerchantNotificationsCubit? cubit;
  final void Function(String route)? onNavigate;

  const MerchantNotificationsScreen({
    super.key,
    this.cubit,
    this.onNavigate,
  });

  @override
  State<MerchantNotificationsScreen> createState() =>
      _MerchantNotificationsScreenState();
}

class _MerchantNotificationsScreenState
    extends State<MerchantNotificationsScreen> {
  final ScrollController _scrollController = ScrollController();

  MerchantNotificationsCubit get _cubit =>
      widget.cubit ?? context.read<MerchantNotificationsCubit>();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _cubit.loadNotifications();
      }
    });
  }

  @override
  void dispose() {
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

  Future<void> _handleNotificationTap(NotificationModel notification) async {
    if (!notification.isRead) {
      await _cubit.markAsRead(notification.id);
    }

    if (!mounted) return;
    final route = NotificationNavigator.resolveRoute(notification);
    if (route != null) {
      if (widget.onNavigate != null) {
        widget.onNavigate!(route);
      } else {
        context.push(route);
      }
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(notification.subject),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification.body),
            const SizedBox(height: 12),
            Text(
              _formatTimestamp(notification.createdAtUtc),
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            if (notification.referenceNumber != null &&
                notification.referenceNumber!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Ref: ${notification.referenceNumber}',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime utc) {
    final local = utc.toLocal();
    return DateFormat('dd MMM yyyy, hh:mm a').format(local);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = _cubit;
    return BlocProvider<MerchantNotificationsCubit>.value(
      value: cubit,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Notifications'),
          actions: [
            BlocBuilder<MerchantNotificationsCubit, MerchantNotificationsState>(
              builder: (context, state) {
                if (state.unreadCount <= 0) return const SizedBox.shrink();
                return TextButton(
                  key: const Key('mark_all_read_button'),
                  onPressed: () => cubit.markAllAsRead(),
                  child: const Text('Mark all read'),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            _FilterBar(
              onFilterSelected: (filter) =>
                  cubit.loadNotifications(filter: filter),
            ),
            Expanded(
              child: BlocBuilder<MerchantNotificationsCubit,
                  MerchantNotificationsState>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.isError && state.notifications.isEmpty) {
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
                                  'Failed to load notifications.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => cubit.loadNotifications(),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (state.notifications.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: () => cubit.loadNotifications(),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.55,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.notifications_none_rounded,
                                    size: 56,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    state.filter == NotificationReadFilter.unread
                                        ? 'No unread notifications'
                                        : 'No notifications yet',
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
                    onRefresh: () => cubit.loadNotifications(),
                    child: ListView.separated(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(12),
                      itemCount: state.notifications.length +
                          (state.hasNextPage ? 1 : 0),
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        if (index >= state.notifications.length) {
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

                        final item = state.notifications[index];
                        return Card(
                          elevation: item.isRead ? 0 : 1.5,
                          color: item.isRead
                              ? null
                              : Theme.of(context)
                                  .colorScheme
                                  .primaryContainer
                                  .withValues(alpha: 0.2),
                          child: ListTile(
                            onTap: () => _handleNotificationTap(item),
                            leading: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Icon(
                                  _iconForNotification(item),
                                  color: item.isRead
                                      ? Colors.grey
                                      : Theme.of(context).colorScheme.primary,
                                ),
                                if (!item.isRead)
                                  Positioned(
                                    right: -2,
                                    top: -2,
                                    child: Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            title: Text(
                              item.subject,
                              style: TextStyle(
                                fontWeight: item.isRead
                                    ? FontWeight.w500
                                    : FontWeight.bold,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(item.body),
                                const SizedBox(height: 4),
                                Text(
                                  _formatTimestamp(item.createdAtUtc),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'read') {
                                  cubit.markAsRead(item.id);
                                } else if (value == 'delete') {
                                  cubit.deleteNotification(item.id);
                                }
                              },
                              itemBuilder: (_) => [
                                if (!item.isRead)
                                  const PopupMenuItem(
                                    value: 'read',
                                    child: Text('Mark as read'),
                                  ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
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

  IconData _iconForNotification(NotificationModel item) {
    switch (item.referenceType?.toLowerCase()) {
      case 'order':
        return Icons.shopping_bag_outlined;
      case 'return':
        return Icons.assignment_return_outlined;
      case 'inventory':
        return Icons.inventory_2_outlined;
      case 'supportticket':
        return Icons.support_agent_outlined;
      case 'review':
        return Icons.star_outline_rounded;
      default:
        return Icons.notifications_outlined;
    }
  }
}

class _FilterBar extends StatelessWidget {
  final ValueChanged<NotificationReadFilter> onFilterSelected;

  const _FilterBar({required this.onFilterSelected});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MerchantNotificationsCubit, MerchantNotificationsState>(
      buildWhen: (prev, curr) => prev.filter != curr.filter,
      builder: (context, state) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: state.filter == NotificationReadFilter.all,
                onSelected: (_) =>
                    onFilterSelected(NotificationReadFilter.all),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Unread'),
                selected: state.filter == NotificationReadFilter.unread,
                onSelected: (_) =>
                    onFilterSelected(NotificationReadFilter.unread),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Read'),
                selected: state.filter == NotificationReadFilter.read,
                onSelected: (_) =>
                    onFilterSelected(NotificationReadFilter.read),
              ),
            ],
          ),
        );
      },
    );
  }
}
