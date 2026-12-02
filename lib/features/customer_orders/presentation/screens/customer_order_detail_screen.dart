import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/customer_order_detail_cubit.dart';
import '../bloc/customer_order_detail_state.dart';
import '../utils/order_enum_labels.dart';

class CustomerOrderDetailScreen extends StatefulWidget {
  final String orderId;

  const CustomerOrderDetailScreen({super.key, required this.orderId});

  @override
  State<CustomerOrderDetailScreen> createState() => _CustomerOrderDetailScreenState();
}

class _CustomerOrderDetailScreenState extends State<CustomerOrderDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CustomerOrderDetailCubit>().loadOrder(widget.orderId);
  }

  Future<void> _showCancelOrderDialog() async {
    final reasonCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Order'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: reasonCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Cancellation Reason',
              hintText: 'Please tell us why you are cancelling',
              border: OutlineInputBorder(),
            ),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Reason is required' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep Order'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(ctx).pop(true);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Cancel Order'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final cubit = context.read<CustomerOrderDetailCubit>();
      final ok = await cubit.cancelOrder(widget.orderId, reasonCtrl.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? 'Order cancelled successfully.' : (cubit.state.errorMessage ?? 'Failed to cancel order.')),
          backgroundColor: ok ? Colors.green : Colors.red,
        ),
      );
    }
  }

  Future<void> _showReturnDialog(List<dynamic> items) async {
    final formKey = GlobalKey<FormState>();
    final reasonCtrl = TextEditingController();
    final descriptionCtrl = TextEditingController();
    int returnType = 1; // 1 = Return, 2 = Replacement
    final selectedQuantities = <int, int>{};
    for (int i = 0; i < items.length; i++) {
      final qty = (items[i]['quantity'] as num?)?.toInt() ?? 1;
      selectedQuantities[i] = qty;
    }

    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Request Return'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: returnType,
                    decoration: const InputDecoration(
                      labelText: 'Request Type',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 1, child: Text('Return & Refund')),
                      DropdownMenuItem(value: 2, child: Text('Replacement')),
                    ],
                    onChanged: (val) => setDialogState(() => returnType = val ?? 1),
                  ),
                  const SizedBox(height: 12),
                  if (items.isNotEmpty) ...[
                    const Text('Items to Return:', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    ...List.generate(items.length, (idx) {
                      final item = items[idx] as Map<String, dynamic>;
                      final maxQty = (item['quantity'] as num?)?.toInt() ?? 1;
                      final currentQty = selectedQuantities[idx] ?? 0;
                      return Row(
                        children: [
                          Expanded(
                            child: Text(
                              item['productName']?.toString() ?? 'Item',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          DropdownButton<int>(
                            value: currentQty,
                            items: List.generate(maxQty + 1, (q) => DropdownMenuItem(value: q, child: Text('Qty: $q'))),
                            onChanged: (q) => setDialogState(() => selectedQuantities[idx] = q ?? 0),
                          ),
                        ],
                      );
                    }),
                    const SizedBox(height: 8),
                  ],
                  TextFormField(
                    controller: reasonCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Return Reason',
                      hintText: 'e.g. Damaged item, Wrong size',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Return reason is required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: descriptionCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Additional Details (Optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final hasAnyItem = items.isEmpty || selectedQuantities.values.any((q) => q > 0);
                if (!hasAnyItem) return;
                if (formKey.currentState!.validate()) {
                  Navigator.of(ctx).pop(true);
                }
              },
              child: const Text('Submit Request'),
            ),
          ],
        ),
      ),
    );

    if (submitted == true && mounted) {
      final combinedReason = descriptionCtrl.text.trim().isEmpty
          ? reasonCtrl.text.trim()
          : '${reasonCtrl.text.trim()} - ${descriptionCtrl.text.trim()}';
      final cubit = context.read<CustomerOrderDetailCubit>();
      final ok = await cubit.requestReturn(
        widget.orderId,
        reason: combinedReason,
        type: returnType,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? 'Return request submitted.' : (cubit.state.errorMessage ?? 'Return request failed.')),
          backgroundColor: ok ? Colors.green : Colors.red,
        ),
      );
    }
  }

  Future<void> _showInvoiceDialog() async {
    final html = await context.read<CustomerOrderDetailCubit>().fetchInvoiceHtml(widget.orderId);
    if (!mounted) return;
    if (html == null || html.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invoice is not available for this order yet.')),
      );
      return;
    }
    final plainPreview = html
        .replaceAll(RegExp(r'<style[^>]*>[\s\S]*?</style>', caseSensitive: false), '')
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tax Invoice'),
        content: SingleChildScrollView(
          child: SelectableText(plainPreview),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Details'),
        actions: [
          IconButton(
            tooltip: 'View Invoice',
            icon: const Icon(Icons.receipt_outlined),
            onPressed: _showInvoiceDialog,
          ),
        ],
      ),
      body: BlocBuilder<CustomerOrderDetailCubit, CustomerOrderDetailState>(
        builder: (context, state) {
          if (state.status == CustomerOrderDetailStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == CustomerOrderDetailStatus.error || state.order == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 12),
                    Text(state.errorMessage ?? 'Failed to load order details.', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => context.read<CustomerOrderDetailCubit>().loadOrder(widget.orderId),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final order = state.order!;
          final orderNumber = order['orderNumber']?.toString() ?? 'Order';
          final rawStatus = order['status'];
          final status = OrderEnumLabels.orderStatus(rawStatus);
          final createdAt = order['createdAt']?.toString().split('T').first ?? '';
          final items = (order['items'] as List<dynamic>?) ?? const [];
          final summary = (order['summary'] as Map<String, dynamic>?) ?? const {};
          final subtotal = (summary['subtotal'] as num?)?.toDouble() ?? 0.0;
          final discountTotal = (summary['discountTotal'] as num?)?.toDouble() ?? 0.0;
          final couponDiscount = (summary['couponDiscount'] as num?)?.toDouble() ?? 0.0;
          final couponCode = order['couponCode']?.toString();
          final shippingFee = (summary['shippingFee'] as num?)?.toDouble() ?? 0.0;
          final taxAmount = (summary['taxAmount'] as num?)?.toDouble() ?? 0.0;
          final grandTotal = (summary['grandTotal'] as num?)?.toDouble() ?? 0.0;
          final shippingAddress = order['shippingAddress'] as Map<String, dynamic>?;
          final paymentMethod = OrderEnumLabels.paymentMethod(order['paymentMethod']);
          final paymentStatus = OrderEnumLabels.paymentStatus(order['paymentStatus']);
          final statusHistory = (order['statusHistory'] as List<dynamic>?) ?? const [];

          final canCancel = CustomerOrderDetailCubit.canCancelOrder(rawStatus);
          final canReturn = CustomerOrderDetailCubit.canRequestReturn(rawStatus);

          return RefreshIndicator(
            onRefresh: () => context.read<CustomerOrderDetailCubit>().loadOrder(widget.orderId),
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
                            Text(orderNumber, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Chip(label: Text(status)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('Placed on $createdAt', style: TextStyle(color: Colors.grey.shade600)),
                        const SizedBox(height: 8),
                        Text('Payment: $paymentMethod ($paymentStatus)', style: const TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Items
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Items', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const Divider(),
                        ...items.map((raw) {
                          final it = raw as Map<String, dynamic>;
                          final qty = (it['quantity'] as num?)?.toInt() ?? 1;
                          final unitPrice = (it['unitPrice'] as num?)?.toDouble() ?? 0.0;
                          final lineTotal = (it['lineTotal'] as num?)?.toDouble() ?? (unitPrice * qty);
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(it['productName']?.toString() ?? 'Item',
                                          style: const TextStyle(fontWeight: FontWeight.w600)),
                                      Text('Qty: $qty × ₹${unitPrice.toStringAsFixed(2)}',
                                          style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                                    ],
                                  ),
                                ),
                                Text('₹${lineTotal.toStringAsFixed(2)}',
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Option B Pricing Summary
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Pricing Summary', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const Divider(),
                        _priceRow('Subtotal', '₹${subtotal.toStringAsFixed(2)}'),
                        if (discountTotal > 0)
                          _priceRow(
                            'Product Savings (Included)',
                            '₹${discountTotal.toStringAsFixed(2)}',
                            valueColor: Colors.green.shade700,
                          ),
                        if (couponDiscount > 0)
                          _priceRow(
                            couponCode != null && couponCode.isNotEmpty
                                ? 'Coupon Discount ($couponCode)'
                                : 'Coupon Discount',
                            '-₹${couponDiscount.toStringAsFixed(2)}',
                            valueColor: Colors.green.shade700,
                          ),
                        _priceRow('Shipping Fee', shippingFee == 0 ? 'Free' : '₹${shippingFee.toStringAsFixed(2)}'),
                        _priceRow('Tax', '₹${taxAmount.toStringAsFixed(2)}'),
                        const Divider(),
                        _priceRow(
                          'Grand Total',
                          '₹${grandTotal.toStringAsFixed(2)}',
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Shipping Address
                if (shippingAddress != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Shipping Address', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text(shippingAddress['fullName']?.toString() ?? ''),
                          Text(
                            '${shippingAddress['line1'] ?? ''}, ${shippingAddress['city'] ?? ''}, ${shippingAddress['state'] ?? ''} - ${shippingAddress['pinCode'] ?? ''}',
                          ),
                          if (shippingAddress['phoneNumber'] != null)
                            Text('Phone: ${shippingAddress['phoneNumber']}'),
                        ],
                      ),
                    ),
                  ),

                // Shipments & Tracking
                if (state.shipments.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Tracking & Shipments', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const Divider(),
                          ...state.shipments.map((s) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.local_shipping_outlined),
                                title: Text('Tracking: ${s['trackingNumber'] ?? 'Pending'}'),
                                subtitle: Text(
                                    '${s['carrier'] ?? 'Courier'} • ${OrderEnumLabels.shipmentStatus(s['status'])}'),
                              )),
                        ],
                      ),
                    ),
                  ),
                ],

                // Returns & Refunds
                if (state.returns.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Returns & Refunds', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const Divider(),
                          ...state.returns.map((r) {
                            final rId = r['id']?.toString() ?? '';
                            final rawReturnStatus = r['status'];
                            final rStatus = OrderEnumLabels.returnStatus(rawReturnStatus);
                            final refundStatus = OrderEnumLabels.refundStatus(r['refundStatus']);
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(r['returnNumber']?.toString() ?? 'Return Request'),
                              subtitle: Text('Status: $rStatus • Refund: $refundStatus'),
                              trailing: CustomerOrderDetailCubit.canCancelReturn(rawReturnStatus)
                                  ? TextButton(
                                      onPressed: () =>
                                          context.read<CustomerOrderDetailCubit>().cancelReturn(widget.orderId, rId),
                                      child: const Text('Cancel Return', style: TextStyle(color: Colors.red)),
                                    )
                                  : null,
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ],

                // Timeline
                if (statusHistory.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Order Timeline', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const Divider(),
                          ...statusHistory.map((h) {
                            final entry = h as Map<String, dynamic>;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    OrderEnumLabels.orderStatus(entry['status']),
                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  Text(
                                    (entry['changedAtUtc'] ?? entry['createdAt'] ?? '').toString().split('T').first,
                                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _showInvoiceDialog,
                        icon: const Icon(Icons.receipt_long),
                        label: const Text('View Invoice'),
                      ),
                    ),
                    if (canCancel) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: state.status == CustomerOrderDetailStatus.submitting
                              ? null
                              : _showCancelOrderDialog,
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                          icon: const Icon(Icons.cancel_outlined),
                          label: const Text('Cancel Order'),
                        ),
                      ),
                    ],
                    if (canReturn) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: state.status == CustomerOrderDetailStatus.submitting
                              ? null
                              : () => _showReturnDialog(items),
                          icon: const Icon(Icons.assignment_return_outlined),
                          label: const Text('Request Return'),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _priceRow(String label, String value, {Color? valueColor, bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 16 : 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              fontSize: isBold ? 16 : 14,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
