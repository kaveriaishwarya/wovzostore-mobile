import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/auth/auth_role.dart';
import '../../../../core/di/injection.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../data/models/review_model.dart';
import '../bloc/merchant_review_detail_cubit.dart';
import '../bloc/merchant_review_detail_state.dart';
import '../bloc/merchant_reviews_cubit.dart';
import '../widgets/review_status_badge.dart';

class MerchantReviewDetailScreen extends StatefulWidget {
  final String reviewId;
  final MerchantReviewDetailCubit? cubit;
  final MerchantReviewsCubit? listCubit;
  final AppRole? roleOverride;

  const MerchantReviewDetailScreen({
    super.key,
    required this.reviewId,
    this.cubit,
    this.listCubit,
    this.roleOverride,
  });

  @override
  State<MerchantReviewDetailScreen> createState() =>
      _MerchantReviewDetailScreenState();
}

class _MerchantReviewDetailScreenState
    extends State<MerchantReviewDetailScreen> {
  late final MerchantReviewDetailCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = widget.cubit ?? sl<MerchantReviewDetailCubit>();
    _cubit.loadReview(widget.reviewId);
  }

  AppRole? _resolveRole() {
    if (widget.roleOverride != null) return widget.roleOverride;
    if (!sl.isRegistered<AuthCubit>()) return null;
    return AuthRoleHelper.fromClaim(sl<AuthCubit>().state.user?.role);
  }

  void _refreshListIfRegistered() {
    if (widget.listCubit != null) {
      widget.listCubit!.loadReviews(refreshProducts: false);
    } else if (sl.isRegistered<MerchantReviewsCubit>()) {
      sl<MerchantReviewsCubit>().loadReviews(refreshProducts: false);
    }
  }

  Future<void> _confirmApprove(ReviewModel review) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Approve Review'),
        content: const Text(
          'Approve this review so it becomes visible on the storefront and counts toward product ratings?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF059669),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Approve'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final ok = await _cubit.approveReview(review.id);
      if (ok) _refreshListIfRegistered();
    }
  }

  Future<void> _promptNotesAndModerate({
    required ReviewModel review,
    required bool isReject,
  }) async {
    final notes = await showDialog<String>(
      context: context,
      builder: (_) => _ModerationNotesDialog(isReject: isReject),
    );

    if (notes != null && notes.isNotEmpty) {
      final ok = isReject
          ? await _cubit.rejectReview(review.id, notes)
          : await _cubit.hideReview(review.id, notes);
      if (ok) _refreshListIfRegistered();
    }
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '—';
    return DateFormat('MMM d, y • hh:mm a').format(dt.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final canModerate = canModerateReviews(_resolveRole());

    return BlocProvider<MerchantReviewDetailCubit>.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(title: const Text('Review Details')),
        body: BlocConsumer<MerchantReviewDetailCubit, MerchantReviewDetailState>(
          listener: (context, state) {
            if (state.successMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.successMessage!)),
              );
            }
            if (state.errorMessage != null && state.review != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state.isLoading && state.review == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.review == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: Colors.red),
                      const SizedBox(height: 12),
                      Text(
                        state.errorMessage ?? 'Failed to load review details.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => _cubit.loadReview(widget.reviewId),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final review = state.review!;
            final theme = Theme.of(context);
            final product = widget.listCubit?.state.productFor(review.productId) ??
                (sl.isRegistered<MerchantReviewsCubit>()
                    ? sl<MerchantReviewsCubit>().state.productFor(review.productId)
                    : null);

            return RefreshIndicator(
              onRefresh: () => _cubit.loadReview(widget.reviewId),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                          color: theme.dividerColor.withValues(alpha: 0.3)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              StarRatingRow(rating: review.rating, size: 22),
                              ReviewStatusBadge(status: review.status),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (review.title.trim().isNotEmpty) ...[
                            Text(
                              review.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                          Text(
                            review.reviewText,
                            style: theme.textTheme.bodyMedium,
                          ),
                          if (review.images.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 72,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: review.images.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (_, i) => ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    review.images[i].imageUrl,
                                    width: 72,
                                    height: 72,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: 72,
                                      height: 72,
                                      color: Colors.grey.shade200,
                                      child: const Icon(Icons.broken_image),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _InfoSection(
                    title: 'Review Metadata',
                    rows: [
                      _MetaRow('Customer', review.customerDisplayName),
                      _MetaRow(
                        'Verified Purchase',
                        review.isVerifiedPurchase ? 'Yes' : 'No',
                      ),
                      _MetaRow(
                        'Product',
                        product?.name ?? review.productId,
                      ),
                      _MetaRow('Submitted', _formatDate(review.createdAtUtc)),
                      if (review.approvedAtUtc != null)
                        _MetaRow('Approved At', _formatDate(review.approvedAtUtc)),
                      if (review.rejectedAtUtc != null)
                        _MetaRow('Rejected At', _formatDate(review.rejectedAtUtc)),
                      if (review.hiddenAtUtc != null)
                        _MetaRow('Hidden At', _formatDate(review.hiddenAtUtc)),
                      _MetaRow('Helpful Votes', '${review.helpfulVotes}'),
                      _MetaRow('Reports', '${review.reportCount}'),
                    ],
                  ),
                  if (canModerate) ...[
                    const SizedBox(height: 16),
                    _InfoSection(
                      title: 'Moderation Actions',
                      rows: [
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            if (review.status != ReviewStatus.approved)
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF059669),
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: state.isSubmitting
                                    ? null
                                    : () => _confirmApprove(review),
                                icon: const Icon(Icons.check),
                                label: const Text('Approve'),
                              ),
                            if (review.status != ReviewStatus.rejected)
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red,
                                  side: const BorderSide(color: Colors.red),
                                ),
                                onPressed: state.isSubmitting
                                    ? null
                                    : () => _promptNotesAndModerate(
                                          review: review,
                                          isReject: true,
                                        ),
                                icon: const Icon(Icons.close),
                                label: const Text('Reject'),
                              ),
                            if (review.status != ReviewStatus.hidden)
                              OutlinedButton.icon(
                                onPressed: state.isSubmitting
                                    ? null
                                    : () => _promptNotesAndModerate(
                                          review: review,
                                          isReject: false,
                                        ),
                                icon: const Icon(Icons.visibility_off_outlined),
                                label: const Text('Hide'),
                              ),
                          ],
                        ),
                      ],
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

class _InfoSection extends StatelessWidget {
  final String title;
  final List<Widget> rows;

  const _InfoSection({required this.title, required this.rows});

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
            ...rows,
          ],
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final String label;
  final String value;

  const _MetaRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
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

class _ModerationNotesDialog extends StatefulWidget {
  final bool isReject;

  const _ModerationNotesDialog({required this.isReject});

  @override
  State<_ModerationNotesDialog> createState() => _ModerationNotesDialogState();
}

class _ModerationNotesDialogState extends State<_ModerationNotesDialog> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isReject ? 'Reject Review' : 'Hide Review'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _notesController,
          maxLines: 3,
          maxLength: 500,
          decoration: InputDecoration(
            labelText: 'Moderation Notes *',
            hintText: widget.isReject
                ? 'Reason for rejecting this review...'
                : 'Reason for hiding this review...',
            border: const OutlineInputBorder(),
          ),
          validator: (val) {
            final trimmed = (val ?? '').trim();
            if (trimmed.isEmpty) {
              return 'Please provide moderation notes.';
            }
            if (trimmed.length > 500) {
              return 'Notes must not exceed 500 characters.';
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor:
                widget.isReject ? Colors.red : const Color(0xFF374151),
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop(_notesController.text.trim());
            }
          },
          child: Text(widget.isReject ? 'Reject' : 'Hide'),
        ),
      ],
    );
  }
}
