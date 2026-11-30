import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/auth/auth_role.dart';
import '../../../../core/di/injection.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../data/models/promotion_model.dart';
import '../bloc/merchant_promotion_detail_cubit.dart';
import '../bloc/merchant_promotion_detail_state.dart';
import '../bloc/merchant_promotions_cubit.dart';
import '../widgets/promotion_status_badge.dart';

class MerchantPromotionDetailScreen extends StatefulWidget {
  final String promotionId;
  final MerchantPromotionDetailCubit? cubit;
  final MerchantPromotionsCubit? listCubit;
  final void Function(String id)? onEditTap;
  final AppRole? roleOverride;

  const MerchantPromotionDetailScreen({
    super.key,
    required this.promotionId,
    this.cubit,
    this.listCubit,
    this.onEditTap,
    this.roleOverride,
  });

  @override
  State<MerchantPromotionDetailScreen> createState() =>
      _MerchantPromotionDetailScreenState();
}

class _MerchantPromotionDetailScreenState
    extends State<MerchantPromotionDetailScreen> {
  late final MerchantPromotionDetailCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = widget.cubit ?? sl<MerchantPromotionDetailCubit>();
    _cubit.loadPromotion(widget.promotionId);
  }

  AppRole? _resolveRole() {
    if (widget.roleOverride != null) return widget.roleOverride;
    if (!sl.isRegistered<AuthCubit>()) return null;
    return AuthRoleHelper.fromClaim(sl<AuthCubit>().state.user?.role);
  }

  void _refreshListIfRegistered() {
    if (widget.listCubit != null) {
      widget.listCubit!.loadPromotions();
    } else if (sl.isRegistered<MerchantPromotionsCubit>()) {
      sl<MerchantPromotionsCubit>().loadPromotions();
    }
  }

  Future<void> _confirmAndRun({
    required String title,
    required String message,
    required String confirmLabel,
    required Color confirmColor,
    required Future<bool> Function() action,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: confirmColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final ok = await action();
      if (ok) {
        _refreshListIfRegistered();
      }
    }
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Indefinite / Immediate';
    return DateFormat('MMM d, y • hh:mm a').format(dt.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final canMutate = canManagePromotions(_resolveRole());

    return BlocProvider<MerchantPromotionDetailCubit>.value(
      value: _cubit,
      child: BlocConsumer<MerchantPromotionDetailCubit,
          MerchantPromotionDetailState>(
        listener: (context, state) {
          if (state.successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.successMessage!)),
            );
          }
          if (state.errorMessage != null && state.promotion != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          final promo = state.promotion;
          return Scaffold(
            appBar: AppBar(
              title: Text(promo?.promotionCode ?? 'Promotion Details'),
              actions: [
                if (canMutate && promo != null && widget.onEditTap != null)
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: 'Edit',
                    onPressed: () => widget.onEditTap!(promo.id),
                  ),
              ],
            ),
            body: _buildBody(context, state, canMutate),
          );
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    MerchantPromotionDetailState state,
    bool canMutate,
  ) {
    if (state.isLoading && state.promotion == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.promotion == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(
                state.errorMessage ?? 'Failed to load promotion details.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _cubit.loadPromotion(widget.promotionId),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final promo = state.promotion!;
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: () => _cubit.loadPromotion(widget.promotionId),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.3)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          promo.promotionCode,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                      PromotionStatusBadge(status: promo.status),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    promo.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  PromotionTypeBadge(type: promo.promotionType),
                  if (promo.description != null &&
                      promo.description!.trim().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      promo.description!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: 'Discount Rules',
            children: [
              _DetailRow('Discount Type', promo.discountType.label),
              _DetailRow('Discount Value', promo.formattedDiscount),
              _DetailRow(
                'Minimum Order Value',
                '\u20B9${promo.minimumOrderAmount.toStringAsFixed(2)}',
              ),
              _DetailRow(
                'Max Discount Cap',
                promo.maximumDiscountAmount != null
                    ? '\u20B9${promo.maximumDiscountAmount!.toStringAsFixed(2)}'
                    : 'No Cap',
              ),
              _DetailRow('Priority', '${promo.priority}'),
              _DetailRow('Stackable', promo.stackable ? 'Yes' : 'No'),
            ],
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: 'Validity & Usage',
            children: [
              _DetailRow('Starts At', _formatDate(promo.startsAtUtc)),
              _DetailRow('Ends At', _formatDate(promo.endsAtUtc)),
              _DetailRow(
                'Usage Count',
                promo.usageLimit != null
                    ? '${promo.usageCount} / ${promo.usageLimit}'
                    : '${promo.usageCount} / Unlimited',
              ),
            ],
          ),
          if (promo.applicableCustomerGroups.isNotEmpty ||
              promo.applicableCategories.isNotEmpty ||
              promo.applicableProducts.isNotEmpty) ...[
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Targeting Scope',
              children: [
                if (promo.applicableCustomerGroups.isNotEmpty)
                  _DetailRow(
                    'Customer Groups',
                    promo.applicableCustomerGroups.join(', '),
                  ),
                if (promo.applicableCategories.isNotEmpty)
                  _DetailRow(
                    'Categories',
                    '${promo.applicableCategories.length} selected',
                  ),
                if (promo.applicableProducts.isNotEmpty)
                  _DetailRow(
                    'Products',
                    '${promo.applicableProducts.length} selected',
                  ),
              ],
            ),
          ],
          if (canMutate) ...[
            const SizedBox(height: 16),
            _SectionCard(
              title: 'Status Operations',
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    if (promo.status == PromotionStatus.draft)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF059669),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: state.isSubmitting
                            ? null
                            : () => _confirmAndRun(
                                  title: 'Activate Promotion',
                                  message:
                                      'Activate "${promo.promotionCode}" so customers can apply it?',
                                  confirmLabel: 'Activate',
                                  confirmColor: const Color(0xFF059669),
                                  action: () =>
                                      _cubit.activatePromotion(promo.id),
                                ),
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Activate'),
                      ),
                    if (promo.status == PromotionStatus.active)
                      OutlinedButton.icon(
                        onPressed: state.isSubmitting
                            ? null
                            : () => _confirmAndRun(
                                  title: 'Deactivate to Draft',
                                  message:
                                      'Deactivate "${promo.promotionCode}" back to Draft? Customers will no longer be able to use it.',
                                  confirmLabel: 'Deactivate',
                                  confirmColor: const Color(0xFFD97706),
                                  action: () =>
                                      _cubit.deactivatePromotion(promo.id),
                                ),
                        icon: const Icon(Icons.pause_circle_outline),
                        label: const Text('Deactivate'),
                      ),
                    if (promo.status == PromotionStatus.draft ||
                        promo.status == PromotionStatus.active)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
                        onPressed: state.isSubmitting
                            ? null
                            : () => _confirmAndRun(
                                  title: 'Force Expiry',
                                  message:
                                      'Mark "${promo.promotionCode}" as Expired? This action is irreversible.',
                                  confirmLabel: 'Expire',
                                  confirmColor: Colors.red,
                                  action: () =>
                                      _cubit.expirePromotion(promo.id),
                                ),
                        icon: const Icon(Icons.cancel_outlined),
                        label: const Text('Force Expire'),
                      ),
                  ],
                ),
                if (promo.status == PromotionStatus.expired ||
                    promo.status == PromotionStatus.depleted)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'This promotion is ${promo.status.label.toLowerCase()} and cannot be reactivated.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
