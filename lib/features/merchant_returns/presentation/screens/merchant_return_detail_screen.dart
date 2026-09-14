import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/di/injection.dart';
import '../bloc/merchant_return_detail_cubit.dart';
import '../../data/models/return_request_model.dart';
import '../../../merchant_orders/data/models/return_summary_model.dart';

class MerchantReturnDetailScreen extends StatelessWidget {
  final String returnId;
  final MerchantReturnDetailCubit? cubit;

  const MerchantReturnDetailScreen({
    super.key,
    required this.returnId,
    this.cubit,
  });

  @override
  Widget build(BuildContext context) {
    final activeCubit = cubit ?? sl<MerchantReturnDetailCubit>();

    return BlocProvider<MerchantReturnDetailCubit>.value(
      value: activeCubit..loadReturn(returnId),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Return Detail'),
        ),
        body: BlocConsumer<MerchantReturnDetailCubit, MerchantReturnDetailState>(
          listener: (context, state) {
            if (state is MerchantReturnDetailActionSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message), backgroundColor: Colors.green),
              );
            } else if (state is MerchantReturnDetailActionFailure) {
              final isConflict = state.statusCode == 409;
              final isValidation = state.statusCode == 422;
              final isDomain = state.statusCode == 400;
              String errorMsg = state.error;
              if (isConflict) {
                errorMsg = 'Conflict: The state has changed. Please refresh and try again. (${state.error})';
              } else if (isValidation) {
                errorMsg = 'Validation Error: Please check your input. (${state.error})';
              } else if (isDomain) {
                errorMsg = 'Invalid Request: ${state.error}';
              }

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(errorMsg), backgroundColor: Colors.red),
              );
            }
          },
          builder: (context, state) {
            if (state is MerchantReturnDetailLoading || state is MerchantReturnDetailInitial) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is MerchantReturnDetailError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Error: ${state.message}', style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<MerchantReturnDetailCubit>().loadReturn(returnId),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            ReturnRequestModel? currentReturn;
            bool isLoadingAction = false;

            if (state is MerchantReturnDetailLoaded) {
              currentReturn = state.returnRequest;
            } else if (state is MerchantReturnDetailActionInProgress) {
              currentReturn = state.returnRequest;
              isLoadingAction = true;
            } else if (state is MerchantReturnDetailActionSuccess) {
              currentReturn = state.returnRequest;
            } else if (state is MerchantReturnDetailActionFailure) {
              currentReturn = state.returnRequest;
            }

            if (currentReturn == null) return const SizedBox.shrink();

            return Stack(
              children: [
                RefreshIndicator(
                  onRefresh: () => context.read<MerchantReturnDetailCubit>().loadReturn(returnId),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildHeaderCard(currentReturn),
                      const SizedBox(height: 16),
                      _buildFinancialsCard(currentReturn),
                      const SizedBox(height: 16),
                      _buildItemsCard(currentReturn),
                      const SizedBox(height: 24),
                      _buildActionButtons(context, currentReturn),
                    ],
                  ),
                ),
                if (isLoadingAction)
                  Container(
                    color: Colors.black.withAlpha(76),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderCard(ReturnRequestModel req) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Return ${req.returnNumber}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            Text('Order: ${req.orderId}'),
            Text('Customer: ${req.customerId}'),
            const SizedBox(height: 8),
            Text('Status: ${req.returnStatus.name}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
            Text('Refund: ${req.refundStatus.name}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
            const SizedBox(height: 8),
            Text('Requested: ${DateFormat.yMMMd().add_jm().format(req.requestedAtUtc)}'),
            if (req.customerComments.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Customer Comments: ${req.customerComments}'),
            ],
            if (req.trackingNumber != null && req.trackingNumber!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Tracking: ${req.trackingNumber}', style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialsCard(ReturnRequestModel req) {
    final formatCurrency = NumberFormat.simpleCurrency();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Financial Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(),
            if (req.totalRefundable != null)
              Text('Total Refundable: ${formatCurrency.format(req.totalRefundable)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
            if (req.refundAmount != null)
              Text('Refunded Amount: ${formatCurrency.format(req.refundAmount)}'),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsCard(ReturnRequestModel req) {
    final formatCurrency = NumberFormat.simpleCurrency();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Returned Items', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(),
            ...req.items.map((item) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Product: ${item.productId}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text('Reason: ${item.reason.name}'),
                          Text('Condition: ${item.condition}'),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${item.quantity}x'),
                        Text(formatCurrency.format(item.unitPrice)),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, ReturnRequestModel req) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (req.returnStatus == ReturnStatus.returnRequested) ...[
          ElevatedButton(
            onPressed: () => _showApproveDialog(context, req.id),
            child: const Text('Approve Return'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => _showRejectDialog(context, req.id),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Reject Return'),
          ),
        ],
        if (req.returnStatus == ReturnStatus.returnApproved) ...[
          ElevatedButton(
            onPressed: () => _showReceiveDialog(context, req.id),
            child: const Text('Mark as Received'),
          ),
        ],
        if ((req.returnStatus == ReturnStatus.returnApproved || req.returnStatus == ReturnStatus.returnReceived) && req.refundStatus == RefundStatus.notInitiated) ...[
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            onPressed: () => _showInitiateRefundDialog(context, req),
            child: const Text('Initiate Refund'),
          ),
        ],
        if (req.refundStatus == RefundStatus.pending) ...[
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
            onPressed: () => _showCompleteRefundDialog(context, req.id),
            child: const Text('Complete Pending Refund'),
          ),
        ],
      ],
    );
  }

  void _showApproveDialog(BuildContext context, String id) {
    final TextEditingController notesController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Approve Return'),
        content: TextField(
          controller: notesController,
          decoration: const InputDecoration(labelText: 'Internal Notes (Optional)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<MerchantReturnDetailCubit>().approveReturn(id, internalNotes: notesController.text.isNotEmpty ? notesController.text : null);
            },
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(BuildContext context, String id) {
    final TextEditingController reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Return'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(labelText: 'Rejection Reason (Required)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              if (reasonController.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              context.read<MerchantReturnDetailCubit>().rejectReturn(id, reasonController.text);
            },
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  void _showReceiveDialog(BuildContext context, String id) {
    final TextEditingController trackingController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Receive Return'),
        content: TextField(
          controller: trackingController,
          decoration: const InputDecoration(labelText: 'Tracking Number (Optional)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<MerchantReturnDetailCubit>().receiveReturn(id, trackingNumber: trackingController.text.isNotEmpty ? trackingController.text : null);
            },
            child: const Text('Receive'),
          ),
        ],
      ),
    );
  }

  void _showInitiateRefundDialog(BuildContext context, ReturnRequestModel req) {
    final TextEditingController amountController = TextEditingController(
      text: req.totalRefundable?.toStringAsFixed(2) ?? '',
    );
    RefundMethod selectedMethod = RefundMethod.originalPayment;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Initiate Refund'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (req.totalRefundable != null)
                  Text('Max Refundable: \$${req.totalRefundable!.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                const SizedBox(height: 16),
                TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Refund Amount'),
                ),
                const SizedBox(height: 16),
                DropdownButton<RefundMethod>(
                  value: selectedMethod,
                  isExpanded: true,
                  items: RefundMethod.values.where((m) => m != RefundMethod.unknown).map((method) {
                    return DropdownMenuItem(
                      value: method,
                      child: Text(method.name),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => selectedMethod = val);
                  },
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () {
                  final amt = double.tryParse(amountController.text);
                  if (amt == null || amt <= 0) return; // Basic client UI check; real validation on server
                  Navigator.pop(ctx);
                  context.read<MerchantReturnDetailCubit>().initiateRefund(req.id, amt, selectedMethod);
                },
                child: const Text('Confirm Refund'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showCompleteRefundDialog(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Complete Refund'),
        content: const Text('Are you sure you want to finalize this pending refund?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<MerchantReturnDetailCubit>().completeRefund(id);
            },
            child: const Text('Complete'),
          ),
        ],
      ),
    );
  }
}
