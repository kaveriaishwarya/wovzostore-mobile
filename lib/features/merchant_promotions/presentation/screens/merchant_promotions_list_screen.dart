import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/auth/auth_role.dart';
import '../../../../core/di/injection.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../data/models/promotion_model.dart';
import '../bloc/merchant_promotions_cubit.dart';
import '../bloc/merchant_promotions_state.dart';
import '../widgets/promotion_card.dart';
import '../widgets/promotion_status_badge.dart';

class MerchantPromotionsListScreen extends StatefulWidget {
  final bool couponsOnly;
  final MerchantPromotionsCubit? cubit;
  final void Function(String id)? onPromotionTap;
  final VoidCallback? onCreateTap;
  final AppRole? roleOverride;

  const MerchantPromotionsListScreen({
    super.key,
    this.couponsOnly = false,
    this.cubit,
    this.onPromotionTap,
    this.onCreateTap,
    this.roleOverride,
  });

  @override
  State<MerchantPromotionsListScreen> createState() =>
      _MerchantPromotionsListScreenState();
}

class _MerchantPromotionsListScreenState
    extends State<MerchantPromotionsListScreen> {
  late final MerchantPromotionsCubit _cubit;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _lookupController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cubit = widget.cubit ?? sl<MerchantPromotionsCubit>();
    if (widget.couponsOnly) {
      _cubit.setPromotionTypeFilter(PromotionType.couponCode);
    } else {
      _cubit.setPromotionTypeFilter(null);
    }
    _cubit.loadPromotions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _lookupController.dispose();
    super.dispose();
  }

  AppRole? _resolveRole() {
    if (widget.roleOverride != null) return widget.roleOverride;
    if (!sl.isRegistered<AuthCubit>()) return null;
    return AuthRoleHelper.fromClaim(sl<AuthCubit>().state.user?.role);
  }

  Future<void> _handleCodeLookup() async {
    final code = _lookupController.text.trim();
    final found = await _cubit.lookupByCode(code);
    if (found != null && mounted) {
      widget.onPromotionTap?.call(found.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.couponsOnly ? 'Coupons' : 'Promotions';
    final entitySingular = widget.couponsOnly ? 'Coupon' : 'Promotion';
    final canMutate = canManagePromotions(_resolveRole());

    return BlocProvider<MerchantPromotionsCubit>.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh $title',
              onPressed: () => _cubit.loadPromotions(),
            ),
          ],
        ),
        floatingActionButton: canMutate && widget.onCreateTap != null
            ? FloatingActionButton.extended(
                onPressed: widget.onCreateTap,
                icon: const Icon(Icons.add),
                label: Text('New $entitySingular'),
              )
            : null,
        body: BlocBuilder<MerchantPromotionsCubit, MerchantPromotionsState>(
          builder: (context, state) {
            return Column(
              children: [
                if (!canMutate)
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
                            'Read-only access: your role cannot create or modify promotions.',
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
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText:
                              'Search active ${title.toLowerCase()} by code or name...',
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
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _lookupController,
                              textCapitalization: TextCapitalization.characters,
                              decoration: InputDecoration(
                                hintText:
                                    'Lookup Draft/Expired by exact code',
                                prefixIcon: const Icon(Icons.qr_code_2),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                isDense: true,
                              ),
                              onChanged: (_) => _cubit.clearLookupError(),
                              onSubmitted: (_) => _handleCodeLookup(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed:
                                state.isLookingUp ? null : _handleCodeLookup,
                            child: state.isLookingUp
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : const Text('Lookup'),
                          ),
                        ],
                      ),
                      if (state.lookupError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              state.lookupError!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      if (!widget.couponsOnly) ...[
                        FilterChip(
                          label: const Text('All Types'),
                          selected: state.promotionTypeFilter == null,
                          onSelected: (_) =>
                              _cubit.setPromotionTypeFilter(null),
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          label: const Text('Automatic'),
                          selected: state.promotionTypeFilter ==
                              PromotionType.automatic,
                          onSelected: (_) => _cubit
                              .setPromotionTypeFilter(PromotionType.automatic),
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          label: const Text('Coupon Code'),
                          selected: state.promotionTypeFilter ==
                              PromotionType.couponCode,
                          onSelected: (_) => _cubit
                              .setPromotionTypeFilter(PromotionType.couponCode),
                        ),
                        const SizedBox(width: 12),
                      ],
                      FilterChip(
                        label: const Text('All Discounts'),
                        selected: state.discountTypeFilter == null,
                        onSelected: (_) => _cubit.setDiscountTypeFilter(null),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('% Off'),
                        selected: state.discountTypeFilter ==
                            DiscountType.percentage,
                        onSelected: (_) => _cubit
                            .setDiscountTypeFilter(DiscountType.percentage),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Flat \u20B9'),
                        selected:
                            state.discountTypeFilter == DiscountType.flat,
                        onSelected: (_) =>
                            _cubit.setDiscountTypeFilter(DiscountType.flat),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Free Shipping'),
                        selected: state.discountTypeFilter ==
                            DiscountType.freeShipping,
                        onSelected: (_) => _cubit
                            .setDiscountTypeFilter(DiscountType.freeShipping),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: _buildBody(context, state, title, entitySingular),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    MerchantPromotionsState state,
    String title,
    String entitySingular,
  ) {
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
                state.errorMessage ?? 'Failed to load ${title.toLowerCase()}.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _cubit.loadPromotions(),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final items = state.paginatedPromotions;
    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _cubit.loadPromotions(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(32),
          children: [
            const SizedBox(height: 48),
            Icon(
              widget.couponsOnly
                  ? Icons.confirmation_number_outlined
                  : Icons.campaign_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No Active $title Found',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create a new ${entitySingular.toLowerCase()} or use Lookup above to inspect Draft, Expired, or Depleted codes.',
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
      onRefresh: () => _cubit.loadPromotions(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
        itemCount: items.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == items.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: OutlinedButton(
                  onPressed: _cubit.loadMore,
                  child: const Text('Load More'),
                ),
              ),
            );
          }
          final promo = items[index];
          return PromotionCard(
            promotion: promo,
            onTap: () => widget.onPromotionTap?.call(promo.id),
          );
        },
      ),
    );
  }
}
