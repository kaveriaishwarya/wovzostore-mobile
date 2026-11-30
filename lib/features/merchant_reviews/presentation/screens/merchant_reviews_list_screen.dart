import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/auth/auth_role.dart';
import '../../../../core/di/injection.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../data/models/review_model.dart';
import '../bloc/merchant_reviews_cubit.dart';
import '../bloc/merchant_reviews_state.dart';
import '../widgets/review_card.dart';
import '../widgets/review_status_badge.dart';

class MerchantReviewsListScreen extends StatefulWidget {
  final MerchantReviewsCubit? cubit;
  final void Function(String reviewId)? onReviewTap;
  final AppRole? roleOverride;

  const MerchantReviewsListScreen({
    super.key,
    this.cubit,
    this.onReviewTap,
    this.roleOverride,
  });

  @override
  State<MerchantReviewsListScreen> createState() =>
      _MerchantReviewsListScreenState();
}

class _MerchantReviewsListScreenState extends State<MerchantReviewsListScreen> {
  late final MerchantReviewsCubit _cubit;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cubit = widget.cubit ?? sl<MerchantReviewsCubit>();
    _cubit.loadReviews();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  AppRole? _resolveRole() {
    if (widget.roleOverride != null) return widget.roleOverride;
    if (!sl.isRegistered<AuthCubit>()) return null;
    return AuthRoleHelper.fromClaim(sl<AuthCubit>().state.user?.role);
  }

  @override
  Widget build(BuildContext context) {
    final canModerate = canModerateReviews(_resolveRole());

    return BlocProvider<MerchantReviewsCubit>.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Reviews Moderation'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh Reviews',
              onPressed: () => _cubit.loadReviews(),
            ),
          ],
        ),
        body: BlocBuilder<MerchantReviewsCubit, MerchantReviewsState>(
          builder: (context, state) {
            return Column(
              children: [
                if (!canModerate)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline,
                            size: 18, color: Color(0xFF92400E)),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Read-only access: your role cannot approve, reject, or hide reviews.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF92400E),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: SegmentedButton<ReviewsListTab>(
                    segments: const [
                      ButtonSegment(
                        value: ReviewsListTab.pendingQueue,
                        label: Text('Pending Queue'),
                        icon: Icon(Icons.hourglass_empty),
                      ),
                      ButtonSegment(
                        value: ReviewsListTab.byProduct,
                        label: Text('By Product'),
                        icon: Icon(Icons.inventory_2_outlined),
                      ),
                    ],
                    selected: {state.activeTab},
                    onSelectionChanged: (selection) {
                      _cubit.switchTab(selection.first);
                    },
                  ),
                ),
                if (state.activeTab == ReviewsListTab.byProduct &&
                    state.products.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: DropdownButtonFormField<String>(
                      initialValue: state.selectedProductId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Select Product',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: state.products
                          .map((p) => DropdownMenuItem(
                                value: p.id,
                                child: Text(
                                  p.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) _cubit.selectProduct(val);
                      },
                    ),
                  ),
                if (state.activeTab == ReviewsListTab.byProduct &&
                    state.statistics != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest
                            .withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Approved Avg: ${state.statistics!.averageRating.toStringAsFixed(1)} ★ (${state.statistics!.reviewCount})',
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 12),
                          ),
                          Text(
                            'P:${state.statistics!.pendingCount} • A:${state.statistics!.approvedCount} • R:${state.statistics!.rejectedCount}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search reviews by title, text, customer, product...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _cubit.setSearchQuery('');
                                setState(() {});
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                    onChanged: (val) {
                      _cubit.setSearchQuery(val);
                      setState(() {});
                    },
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      if (state.activeTab == ReviewsListTab.byProduct) ...[
                        FilterChip(
                          label: const Text('All'),
                          selected: state.statusFilter == null,
                          onSelected: (_) => _cubit.setStatusFilter(null),
                        ),
                        const SizedBox(width: 8),
                        ...ReviewStatus.values.map((s) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(s.label),
                                selected: state.statusFilter == s,
                                onSelected: (_) => _cubit.setStatusFilter(s),
                              ),
                            )),
                      ],
                      FilterChip(
                        label: const Text('All ★'),
                        selected: state.ratingFilter == null,
                        onSelected: (_) => _cubit.setRatingFilter(null),
                      ),
                      const SizedBox(width: 8),
                      for (var r = 5; r >= 1; r--)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text('$r ★'),
                            selected: state.ratingFilter == r,
                            onSelected: (_) => _cubit.setRatingFilter(r),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(child: _buildList(context, state)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, MerchantReviewsState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.isError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(
                state.errorMessage ?? 'Failed to load reviews.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _cubit.loadReviews(),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final items = state.filteredReviews;
    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _cubit.loadReviews(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(32),
          children: [
            const SizedBox(height: 48),
            Icon(
              Icons.rate_review_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              state.activeTab == ReviewsListTab.pendingQueue
                  ? 'No Pending Reviews'
                  : 'No Reviews Found',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              state.activeTab == ReviewsListTab.pendingQueue
                  ? 'All customer reviews have been moderated. Switch to "By Product" to inspect approved or rejected reviews.'
                  : 'No reviews match the selected product and filters.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _cubit.loadReviews(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: items.length + (state.hasNextPage ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == items.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: state.isLoadingMore
                    ? const CircularProgressIndicator()
                    : OutlinedButton(
                        onPressed: _cubit.loadMore,
                        child: const Text('Load More'),
                      ),
              ),
            );
          }

          final review = items[index];
          return ReviewCard(
            review: review,
            product: state.productFor(review.productId),
            onTap: () => widget.onReviewTap?.call(review.id),
          );
        },
      ),
    );
  }
}
