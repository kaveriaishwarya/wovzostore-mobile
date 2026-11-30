import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/auth/auth_role.dart';
import '../../../../core/di/injection.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../bloc/merchant_banner_detail_cubit.dart';
import '../bloc/merchant_banner_detail_state.dart';
import '../bloc/merchant_banners_cubit.dart';
import '../widgets/banner_status_badge.dart';

class MerchantBannerDetailScreen extends StatefulWidget {
  final String bannerId;
  final MerchantBannerDetailCubit? cubit;
  final MerchantBannersCubit? listCubit;
  final void Function(String id)? onEditTap;
  final AppRole? roleOverride;

  const MerchantBannerDetailScreen({
    super.key,
    required this.bannerId,
    this.cubit,
    this.listCubit,
    this.onEditTap,
    this.roleOverride,
  });

  @override
  State<MerchantBannerDetailScreen> createState() =>
      _MerchantBannerDetailScreenState();
}

class _MerchantBannerDetailScreenState
    extends State<MerchantBannerDetailScreen> {
  late final MerchantBannerDetailCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = widget.cubit ?? sl<MerchantBannerDetailCubit>();
    _cubit.loadBanner(widget.bannerId);
  }

  AppRole? _resolveRole() {
    if (widget.roleOverride != null) return widget.roleOverride;
    if (!sl.isRegistered<AuthCubit>()) return null;
    return AuthRoleHelper.fromClaim(sl<AuthCubit>().state.user?.role);
  }

  void _refreshListIfRegistered() {
    if (widget.listCubit != null) {
      widget.listCubit!.loadBanners();
    } else if (sl.isRegistered<MerchantBannersCubit>()) {
      sl<MerchantBannersCubit>().loadBanners();
    }
  }

  Future<void> _confirmAndRun({
    required String title,
    required String message,
    required String confirmLabel,
    required Color confirmColor,
    required Future<bool> Function() action,
    bool popOnSuccess = false,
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
        if (popOnSuccess && mounted) {
          Navigator.of(context).pop();
        }
      }
    }
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Indefinite / Immediate';
    return DateFormat('MMM d, y • hh:mm a').format(dt.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final canManage = canManageBanners(_resolveRole());

    return BlocProvider<MerchantBannerDetailCubit>.value(
      value: _cubit,
      child: BlocConsumer<MerchantBannerDetailCubit, MerchantBannerDetailState>(
        listener: (context, state) {
          if (state.successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.successMessage!)),
            );
          }
          if (state.errorMessage != null && state.banner != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          final banner = state.banner;
          return Scaffold(
            appBar: AppBar(
              title: Text(banner?.title ?? 'Banner Details'),
              actions: [
                if (canManage && banner != null && widget.onEditTap != null)
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: 'Edit Banner',
                    onPressed: () => widget.onEditTap!(banner.id),
                  ),
              ],
            ),
            body: _buildBody(context, state, canManage),
          );
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    MerchantBannerDetailState state,
    bool canManage,
  ) {
    if (state.isLoading && state.banner == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.banner == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(
                state.errorMessage ?? 'Failed to load banner details.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _cubit.loadBanner(widget.bannerId),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final banner = state.banner!;
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: () => _cubit.loadBanner(widget.bannerId),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 0,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 7,
                  child: banner.imageUrl.isNotEmpty
                      ? Image.network(
                          banner.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: theme.colorScheme.surfaceContainerHighest,
                            child: const Center(
                              child: Icon(Icons.broken_image, size: 40),
                            ),
                          ),
                        )
                      : Container(
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: const Center(
                            child: Icon(Icons.image_outlined, size: 40),
                          ),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          banner.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      BannerStatusBadge(isActive: banner.isActive),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: 'Configuration & Scheduling',
            children: [
              _DetailRow('Link Type', banner.linkType.label),
              _DetailRow(
                'Link Target',
                banner.linkValue != null && banner.linkValue!.isNotEmpty
                    ? banner.linkValue!
                    : '—',
              ),
              _DetailRow('Display Order', '${banner.sortOrder}'),
              _DetailRow('Valid From', _formatDate(banner.validFrom)),
              _DetailRow('Valid Until', _formatDate(banner.validUntil)),
              _DetailRow('Image URL', banner.imageUrl),
            ],
          ),
          if (canManage) ...[
            const SizedBox(height: 16),
            _SectionCard(
              title: 'Banner Actions',
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    if (!banner.isActive)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF059669),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: state.isSubmitting
                            ? null
                            : () => _confirmAndRun(
                                  title: 'Activate Banner',
                                  message:
                                      'Make "${banner.title}" visible on the customer storefront?',
                                  confirmLabel: 'Activate',
                                  confirmColor: const Color(0xFF059669),
                                  action: () => _cubit.activateBanner(banner.id),
                                ),
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Activate'),
                      ),
                    if (banner.isActive)
                      OutlinedButton.icon(
                        onPressed: state.isSubmitting
                            ? null
                            : () => _confirmAndRun(
                                  title: 'Deactivate Banner',
                                  message:
                                      'Hide "${banner.title}" from the customer storefront?',
                                  confirmLabel: 'Deactivate',
                                  confirmColor: const Color(0xFFD97706),
                                  action: () =>
                                      _cubit.deactivateBanner(banner.id),
                                ),
                        icon: const Icon(Icons.pause_circle_outline),
                        label: const Text('Deactivate'),
                      ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                      onPressed: state.isSubmitting
                          ? null
                          : () => _confirmAndRun(
                                title: 'Delete Banner',
                                message:
                                    'Permanently delete "${banner.title}"? This cannot be undone.',
                                confirmLabel: 'Delete',
                                confirmColor: Colors.red,
                                action: () => _cubit.deleteBanner(banner.id),
                                popOnSuccess: true,
                              ),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete'),
                    ),
                  ],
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
            width: 120,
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
