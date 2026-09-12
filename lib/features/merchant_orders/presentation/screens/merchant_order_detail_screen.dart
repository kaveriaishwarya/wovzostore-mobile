import '../../data/models/return_summary_model.dart';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/di/injection.dart';
import '../bloc/merchant_order_detail_cubit.dart';
import '../bloc/merchant_order_detail_state.dart';
import '../widgets/order_status_action_dialog.dart';
import '../widgets/order_status_badge.dart';

class MerchantOrderDetailScreen extends StatelessWidget {
  final String orderId;
  final MerchantOrderDetailCubit? cubit;

  const MerchantOrderDetailScreen({
    super.key,
    required this.orderId,
    this.cubit,
  });

  void _showActionDialog(
    BuildContext context,
    String title,
    bool isCancellation,
    Function(String comment) onConfirm,
  ) {
    showDialog(
      context: context,
      builder: (_) => OrderStatusActionDialog(
        title: title,
        isCancellation: isCancellation,
        onConfirm: onConfirm,
      ),
    );
  }

  Future<void> _shareInvoice(BuildContext context, String orderNumber, List<int> bytes) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/Invoice_$orderNumber.html');
      await file.writeAsBytes(bytes, flush: true);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'text/html')],
        text: 'Tax Invoice for Order #$orderNumber',
        subject: 'Tax Invoice $orderNumber',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to share invoice: $e')),
        );
      }
    }
  }

  Widget _buildInvoiceCard(BuildContext context, MerchantOrderDetailState state, String orderNumber) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.receipt_long, color: Theme.of(context).primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      'Tax Invoice (GST)',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                if (state.invoiceBytes != null)
                  const Chip(
                    label: Text('Generated', style: TextStyle(fontSize: 10, color: Colors.green)),
                    backgroundColor: Color(0xFFE8F5E9),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Persisted backend GST invoice with statutory details.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            if (state.isInvoiceLoading)
              const Row(
                children: [
                  SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                  SizedBox(width: 12),
                  Text('Fetching tax invoice from server...', style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
                ],
              )
            else if (state.invoiceError != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Error: ${state.invoiceError}', style: const TextStyle(color: Colors.red, fontSize: 12)),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => context.read<MerchantOrderDetailCubit>().loadInvoice(orderId),
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Retry Fetch Invoice'),
                  ),
                ],
              )
            else if (state.invoiceBytes != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Text(
                        utf8.decode(state.invoiceBytes!),
                        maxLines: 6,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: 'monospace', fontSize: 10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _shareInvoice(context, orderNumber, state.invoiceBytes!),
                        icon: const Icon(Icons.print, size: 18),
                        label: const Text('Print / Share HTML Invoice'),
                      ),
                    ],
                  ),
                ],
              )
            else
              ElevatedButton.icon(
                onPressed: () => context.read<MerchantOrderDetailCubit>().loadInvoice(orderId),
                icon: const Icon(Icons.download, size: 18),
                label: const Text('Fetch & View Tax Invoice'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, int status, bool isUpdating) {
    final cubit = context.read<MerchantOrderDetailCubit>();

    final buttons = <Widget>[];

    void handleAction(VoidCallback action) {
      if (isUpdating) return;
      action();
    }

    if (status == 1) {
      buttons.add(
        ElevatedButton.icon(
          onPressed: isUpdating
              ? null
              : () => handleAction(() => _showActionDialog(
                    context,
                    'Confirm Order',
                    false,
                    (comment) => cubit.confirmOrder(orderId, comment: comment),
                  )),
          icon: const Icon(Icons.check_circle_outline),
          label: const Text('Confirm Order'),
        ),
      );
    }

    if (status == 2) {
      buttons.add(
        ElevatedButton.icon(
          onPressed: isUpdating
              ? null
              : () => handleAction(() => _showActionDialog(
                    context,
                    'Start Processing Order',
                    false,
                    (comment) => cubit.startProcessingOrder(orderId, comment: comment),
                  )),
          icon: const Icon(Icons.build_circle_outlined),
          label: const Text('Process Order'),
        ),
      );
    }

    if (status == 7) {
      buttons.add(
        ElevatedButton.icon(
          onPressed: isUpdating
              ? null
              : () => handleAction(() => _showActionDialog(
                    context,
                    'Pack Order',
                    false,
                    (comment) => cubit.packOrder(orderId, comment: comment),
                  )),
          icon: const Icon(Icons.inventory_2_outlined),
          label: const Text('Pack Order'),
        ),
      );
    }

    if (status == 3) {
      buttons.add(
        ElevatedButton.icon(
          onPressed: isUpdating
              ? null
              : () => handleAction(() => _showActionDialog(
                    context,
                    'Ship Order',
                    false,
                    (comment) => cubit.shipOrder(orderId, comment: comment),
                  )),
          icon: const Icon(Icons.local_shipping_outlined),
          label: const Text('Ship Order'),
        ),
      );
    }

    if (status == 4) {
      buttons.add(
        ElevatedButton.icon(
          onPressed: isUpdating
              ? null
              : () => handleAction(() => _showActionDialog(
                    context,
                    'Out for Delivery',
                    false,
                    (comment) => cubit.markOutForDelivery(orderId, comment: comment),
                  )),
          icon: const Icon(Icons.two_wheeler),
          label: const Text('Out for Delivery'),
        ),
      );
    }

    if (status == 4 || status == 5) {
      buttons.add(
        ElevatedButton.icon(
          onPressed: isUpdating
              ? null
              : () => handleAction(() => _showActionDialog(
                    context,
                    'Deliver Order',
                    false,
                    (comment) => cubit.deliverOrder(orderId, comment: comment),
                  )),
          icon: const Icon(Icons.check_circle),
          label: const Text('Mark Delivered'),
        ),
      );
    }

    if (status >= 1 && status < 6 && status != 10) {
      buttons.add(
        OutlinedButton.icon(
          onPressed: isUpdating
              ? null
              : () => handleAction(() => _showActionDialog(
                    context,
                    'Cancel Order',
                    true,
                    (reason) => cubit.cancelOrder(orderId, reason),
                  )),
          icon: const Icon(Icons.cancel_outlined, color: Colors.red),
          label: const Text('Cancel Order', style: TextStyle(color: Colors.red)),
        ),
      );
    }

    for (final ret in cubit.state.returnRequests) {
      if (ret.returnStatus == ReturnStatus.returnRequested) {
        buttons.add(
          ElevatedButton.icon(
            onPressed: isUpdating
                ? null
                : () => handleAction(() => _showActionDialog(
                      context,
                      'Approve Return (${ret.returnNumber})',
                      false,
                      (notes) => cubit.approveCanonicalReturn(ret.id, internalNotes: notes),
                    )),
            icon: const Icon(Icons.assignment_return),
            label: Text('Approve Return ${ret.returnNumber}'),
          ),
        );
      } else if (ret.returnStatus == ReturnStatus.returnApproved) {
        buttons.add(
          ElevatedButton.icon(
            onPressed: isUpdating
                ? null
                : () => handleAction(() => _showActionDialog(
                      context,
                      'Receive Return (${ret.returnNumber})',
                      false,
                      (tracking) => cubit.receiveCanonicalReturn(ret.id, trackingNumber: tracking),
                    )),
            icon: const Icon(Icons.check_circle_outline),
            label: Text('Receive Return ${ret.returnNumber}'),
          ),
        );
      }
    }

    if (buttons.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isUpdating)
            const Padding(
              padding: EdgeInsets.only(bottom: 8.0),
              child: Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Text('Updating order status...', style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
                ],
              ),
            ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: buttons,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeCubit = cubit ?? sl<MerchantOrderDetailCubit>();

    return BlocProvider<MerchantOrderDetailCubit>.value(
      value: activeCubit..loadOrder(orderId),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Order Details'),
        ),
        body: BlocConsumer<MerchantOrderDetailCubit, MerchantOrderDetailState>(
          listener: (context, state) {
            if (state.isError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage ?? 'Operation failed')),
              );
            } else if (state.isSuccess && state.order != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Order status: ${state.order!.statusName}')),
              );
            }
          },
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.isError && state.order == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(state.errorMessage ?? 'Failed to load order'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context.read<MerchantOrderDetailCubit>().loadOrder(orderId),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            final order = state.order;
            if (order == null) {
              return const Center(child: Text('Order not found.'));
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                order.orderNumber,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              OrderStatusBadge(
                                status: order.status,
                                statusName: order.statusName,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('Placed on: ${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year} ${order.createdAt.hour}:${order.createdAt.minute}'),
                          Text('Payment: ${order.paymentStatusName} via ${order.paymentMethodName}'),
                          _buildActionButtons(context, order.status, state.isUpdating),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInvoiceCard(context, state, order.orderNumber),
                  const SizedBox(height: 16),
                  if (order.shippingAddress != null) ...[
                    Text('Shipping Address', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(order.shippingAddress!.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text(order.shippingAddress!.phoneNumber),
                            Text('${order.shippingAddress!.line1}${order.shippingAddress!.line2 != null ? ', ${order.shippingAddress!.line2}' : ''}'),
                            Text('${order.shippingAddress!.city}, ${order.shippingAddress!.state} - ${order.shippingAddress!.pinCode}'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Text('Order Items (${order.items.length})', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...order.items.map((item) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(item.productName),
                        subtitle: Text('${item.variantName} (SKU: ${item.sku}) x ${item.quantity}'),
                        trailing: Text('₹${item.lineTotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                  Text('Payment & Pricing Summary', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        children: [
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Subtotal'), Text('₹${order.summary.subtotal.toStringAsFixed(2)}')]),
                          const SizedBox(height: 4),
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Shipping Fee'), Text('₹${order.summary.shippingFee.toStringAsFixed(2)}')]),
                          const SizedBox(height: 4),
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Discount'), Text('-₹${order.summary.discountTotal.toStringAsFixed(2)}')]),
                          const SizedBox(height: 4),
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Tax'), Text('₹${order.summary.taxAmount.toStringAsFixed(2)}')]),
                          const Divider(),
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Text('Grand Total', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                            Text('₹${order.summary.grandTotal.toStringAsFixed(2)}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor)),
                          ]),
                        ],
                      ),
                    ),
                  ),
                  if (order.statusHistory.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text('Status History', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          children: order.statusHistory.map((history) {
                            return ListTile(
                              dense: true,
                              title: Text(history.statusName),
                              subtitle: Text(history.comment ?? 'No comment'),
                              trailing: Text('${history.changedAt.day}/${history.changedAt.month}'),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

