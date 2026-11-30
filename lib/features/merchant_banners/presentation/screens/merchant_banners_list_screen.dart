import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/auth/auth_role.dart';
import '../../../../core/di/injection.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../data/models/merchant_banner_model.dart';
import '../bloc/merchant_banners_cubit.dart';
import '../bloc/merchant_banners_state.dart';
import '../widgets/banner_card.dart';
import '../widgets/banner_status_badge.dart';

class MerchantBannersListScreen extends StatefulWidget {
  final MerchantBannersCubit? cubit;
  final void Function(String id)? onBannerTap;
  final VoidCallback? onCreateTap;
  final AppRole? roleOverride;

  const MerchantBannersListScreen({
    super.key,
    this.cubit,
    this.onBannerTap,
    this.onCreateTap,
    this.roleOverride,
  });

  @override
  State<MerchantBannersListScreen> createState() =>
      _MerchantBannersListScreenState();
}

class _MerchantBannersListScreenState extends State<MerchantBannersListScreen> {
  late final MerchantBannersCubit _cubit;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cubit = widget.cubit ?? sl<MerchantBannersCubit>();
    _cubit.loadBanners();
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
    final canManage = canManageBanners(_resolveRole());

    return BlocProvider<MerchantBannersCubit>.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Banners'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh Banners',
              onPressed: () => _cubit.loadBanners(),
            ),
          ],
        ),
        floatingActionButton: canManage && widget.onCreateTap != null
            ? FloatingActionButton.extended(
                onPressed: widget.onCreateTap,
                icon: const Icon(Icons.add),
                label: const Text('New Banner'),
              )
            : null,
        body: BlocBuilder<MerchantBannersCubit, MerchantBannersState>(
          builder: (context, state) {
            return Column(
              children: [
                if (!canManage)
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
                            'Read-only access: your role cannot create or modify banners.',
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
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search banners by title or target...',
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
                      FilterChip(
                        label: const Text('All'),
                        selected: state.statusFilter == null,
                        onSelected: (_) => _cubit.setStatusFilter(null),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Active'),
                        selected: state.statusFilter == true,
                        onSelected: (_) => _cubit.setStatusFilter(true),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Inactive'),
                        selected: state.statusFilter == false,
                        onSelected: (_) => _cubit.setStatusFilter(false),
                      ),
                      const SizedBox(width: 12),
                      FilterChip(
                        label: const Text('All Targets'),
                        selected: state.linkTypeFilter == null,
                        onSelected: (_) => _cubit.setLinkTypeFilter(null),
                      ),
                      const SizedBox(width: 8),
                      ...BannerLinkType.values.map(
                        (t) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(t.label),
                            selected: state.linkTypeFilter == t,
                            onSelected: (_) => _cubit.setLinkTypeFilter(t),
                          ),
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

  Widget _buildList(BuildContext context, MerchantBannersState state) {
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
                state.errorMessage ?? 'Failed to load banners.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _cubit.loadBanners(),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final items = state.filteredBanners;
    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _cubit.loadBanners(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(32),
          children: [
            const SizedBox(height: 48),
            Icon(
              Icons.view_carousel_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No Banners Found',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create a homepage banner to promote featured products, categories, or campaigns.',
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
      onRefresh: () => _cubit.loadBanners(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final banner = items[index];
          return BannerCard(
            banner: banner,
            onTap: () => widget.onBannerTap?.call(banner.id),
          );
        },
      ),
    );
  }
}
