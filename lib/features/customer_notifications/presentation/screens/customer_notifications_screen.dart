import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../merchant_notifications/data/models/notification_model.dart';
import '../../../merchant_notifications/presentation/bloc/merchant_notifications_cubit.dart';
import '../../../merchant_notifications/presentation/bloc/merchant_notifications_state.dart';
import '../../../store_context/presentation/bloc/store_context_cubit.dart';
import '../../../store_context/presentation/bloc/store_context_state.dart';

class CustomerNotificationsScreen extends StatefulWidget {
  const CustomerNotificationsScreen({super.key});

  @override
  State<CustomerNotificationsScreen> createState() => _CustomerNotificationsScreenState();
}

class _CustomerNotificationsScreenState extends State<CustomerNotificationsScreen> {
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncAndLoad();
    });
  }

  Future<void> _syncAndLoad() async {
    final cubit = context.read<MerchantNotificationsCubit>();
    try {
      final authState = context.read<AuthCubit?>()?.state;
      final storeState = context.read<StoreContextCubit?>()?.state;
      final storeId = storeState is StoreContextLoaded ? storeState.activeStoreId : null;
      if (authState?.user?.userId != null && storeId != null) {
        await cubit.syncContext(userId: authState!.user!.userId, storeId: storeId);
      }
    } catch (_) {}
    await cubit.loadNotifications();
  }

  String _categoryFor(NotificationModel n) {
    final type = '${n.eventType ?? ''} ${n.referenceType ?? ''}'.toLowerCase();
    if (type.contains('return') || type.contains('refund')) return 'Returns';
    if (type.contains('payment')) return 'Payments';
    if (type.contains('order') || type.contains('shipment')) return 'Orders';
    if (type.contains('support') || type.contains('ticket')) return 'Support';
    return 'General';
  }

  void _handleTap(NotificationModel n) {
    if (!n.isRead) {
      context.read<MerchantNotificationsCubit>().markAsRead(n.id);
    }
    final refType = (n.referenceType ?? '').toLowerCase();
    final refId = n.referenceId;
    if (refId != null && refId.isNotEmpty) {
      if (refType.contains('order') || refType.contains('shipment') || refType.contains('return')) {
        context.push('/orders/$refId');
        return;
      }
      if (refType.contains('ticket') || refType.contains('support')) {
        context.push('/support/$refId');
        return;
      }
      if (refType.contains('product')) {
        context.push('/products/$refId');
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const categories = ['All', 'Orders', 'Payments', 'Returns', 'Support', 'General'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          BlocBuilder<MerchantNotificationsCubit, MerchantNotificationsState>(
            builder: (context, state) {
              if (state.unreadCount <= 0) return const SizedBox.shrink();
              return TextButton(
                onPressed: () => context.read<MerchantNotificationsCubit>().markAllAsRead(),
                child: const Text('Mark all read'),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<MerchantNotificationsCubit, MerchantNotificationsState>(
        builder: (context, state) {
          if (state.status == MerchantNotificationsStatus.loading && state.notifications.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == MerchantNotificationsStatus.error && state.notifications.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 12),
                    Text(state.errorMessage ?? 'Failed to load notifications.', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => context.read<MerchantNotificationsCubit>().loadNotifications(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final filtered = _selectedCategory == 'All'
              ? state.notifications
              : state.notifications.where((n) => _categoryFor(n) == _selectedCategory).toList();

          return Column(
            children: [
              // Read filter + Category filter
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: state.filter == NotificationReadFilter.all,
                      onSelected: (_) => context
                          .read<MerchantNotificationsCubit>()
                          .loadNotifications(filter: NotificationReadFilter.all),
                    ),
                    const SizedBox(width: 6),
                    ChoiceChip(
                      label: Text('Unread (${state.unreadCount})'),
                      selected: state.filter == NotificationReadFilter.unread,
                      onSelected: (_) => context
                          .read<MerchantNotificationsCubit>()
                          .loadNotifications(filter: NotificationReadFilter.unread),
                    ),
                    const SizedBox(width: 12),
                    ...categories.where((c) => c != 'All').map(
                          (cat) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: FilterChip(
                              label: Text(cat),
                              selected: _selectedCategory == cat,
                              onSelected: (selected) {
                                setState(() => _selectedCategory = selected ? cat : 'All');
                              },
                            ),
                          ),
                        ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.notifications_none, size: 64, color: Colors.grey.shade400),
                              const SizedBox(height: 16),
                              const Text('No notifications', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Text(
                                'Order updates and support replies will appear here.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => context.read<MerchantNotificationsCubit>().loadNotifications(),
                        child: ListView.separated(
                          padding: const EdgeInsets.all(12),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final item = filtered[index];
                            final category = _categoryFor(item);
                            return Card(
                              color: item.isRead ? null : Colors.blue.shade50.withValues(alpha: 0.45),
                              child: ListTile(
                                onTap: () => _handleTap(item),
                                leading: CircleAvatar(
                                  backgroundColor: item.isRead ? Colors.grey.shade200 : const Color(0xFF2563EB),
                                  child: Icon(
                                    item.isRead ? Icons.notifications_none : Icons.notifications_active,
                                    color: item.isRead ? Colors.grey.shade700 : Colors.white,
                                  ),
                                ),
                                title: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.subject,
                                        style: TextStyle(
                                          fontWeight: item.isRead ? FontWeight.w500 : FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade200,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(category, style: const TextStyle(fontSize: 11)),
                                    ),
                                  ],
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(item.body),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.createdAtUtc.toLocal().toString().split('.').first,
                                      style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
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
