import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/di/injection.dart';
import '../bloc/merchant_return_list_cubit.dart';

class MerchantReturnListScreen extends StatelessWidget {
  final MerchantReturnListCubit? cubit;
  final Function(String returnId)? onReturnTap;

  const MerchantReturnListScreen({
    super.key,
    this.cubit,
    this.onReturnTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeCubit = cubit ?? sl<MerchantReturnListCubit>();

    return BlocProvider<MerchantReturnListCubit>.value(
      value: activeCubit..loadReturns(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Returns & Refunds'),
        ),
        body: BlocBuilder<MerchantReturnListCubit, MerchantReturnListState>(
          builder: (context, state) {
            if (state is MerchantReturnListLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is MerchantReturnListError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Error: ${state.message}', style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<MerchantReturnListCubit>().loadReturns(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            } else if (state is MerchantReturnListLoaded) {
              final returns = state.returns;
              if (returns.isEmpty) {
                return const Center(child: Text('No returns found.'));
              }

              return RefreshIndicator(
                onRefresh: () => context.read<MerchantReturnListCubit>().loadReturns(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: returns.length,
                  itemBuilder: (context, index) {
                    final item = returns[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text('Return: ${item.returnNumber}'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Order: ${item.orderId}'),
                            Text('Requested: ${DateFormat.yMMMd().format(item.requestedAtUtc)}'),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                _buildBadge(item.returnStatus.name, Colors.blue),
                                const SizedBox(width: 8),
                                _buildBadge(item.refundStatus.name, Colors.orange),
                              ],
                            ),
                          ],
                        ),
                        onTap: () {
                          if (onReturnTap != null) {
                            onReturnTap!(item.id);
                          }
                        },
                      ),
                    );
                  },
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
