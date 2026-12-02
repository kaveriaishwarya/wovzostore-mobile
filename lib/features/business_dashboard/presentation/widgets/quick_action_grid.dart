import 'package:flutter/material.dart';

class QuickActionGrid extends StatelessWidget {
  final VoidCallback? onPosTap;
  final VoidCallback? onOrdersTap;
  final VoidCallback? onReturnsTap;
  final VoidCallback? onProductsTap;
  final VoidCallback? onInventoryTap;
  final VoidCallback? onCustomersTap;
  final VoidCallback? onAnalyticsTap;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onStaffTap;
  final VoidCallback? onSuppliersTap;
  final VoidCallback? onPurchasesTap;
  final VoidCallback? onStockMovementsTap;
  final VoidCallback? onSupportTap;
  final VoidCallback? onPromotionsTap;
  final VoidCallback? onCouponsTap;
  final VoidCallback? onReviewsTap;
  final VoidCallback? onBannersTap;
  final VoidCallback? onAppearanceTap;
  final VoidCallback? onOnboardingTap;

  const QuickActionGrid({
    super.key,
    this.onPosTap,
    this.onOrdersTap,
    this.onReturnsTap,
    this.onProductsTap,
    this.onInventoryTap,
    this.onCustomersTap,
    this.onAnalyticsTap,
    this.onSettingsTap,
    this.onStaffTap,
    this.onSuppliersTap,
    this.onPurchasesTap,
    this.onStockMovementsTap,
    this.onSupportTap,
    this.onPromotionsTap,
    this.onCouponsTap,
    this.onReviewsTap,
    this.onBannersTap,
    this.onAppearanceTap,
    this.onOnboardingTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final actions = [
      _ActionItem('POS', Icons.point_of_sale, theme.colorScheme.secondary, onPosTap),
      _ActionItem('Orders', Icons.shopping_bag_outlined, theme.colorScheme.primary, onOrdersTap),
      _ActionItem('Returns', Icons.assignment_return_outlined, theme.colorScheme.primary, onReturnsTap),
      _ActionItem('Products', Icons.inventory_2_outlined, theme.colorScheme.primary, onProductsTap),
      _ActionItem('Purchases', Icons.shopping_cart_checkout_outlined, theme.colorScheme.primary, onPurchasesTap),
      _ActionItem('Suppliers', Icons.local_shipping_outlined, theme.colorScheme.primary, onSuppliersTap),
      _ActionItem('Stock Audit', Icons.warehouse_outlined, theme.colorScheme.primary, onStockMovementsTap ?? onInventoryTap),
      _ActionItem('Customers', Icons.people_outline, theme.colorScheme.primary, onCustomersTap),
      _ActionItem('Analytics', Icons.analytics_outlined, theme.colorScheme.primary, onAnalyticsTap),
      _ActionItem('Settings', Icons.settings_outlined, theme.colorScheme.primary, onSettingsTap),
      _ActionItem('Staff', Icons.manage_accounts_outlined, theme.colorScheme.primary, onStaffTap),
      _ActionItem('Support', Icons.support_agent_outlined, theme.colorScheme.primary, onSupportTap),
      _ActionItem('Promotions', Icons.campaign_outlined, theme.colorScheme.primary, onPromotionsTap),
      _ActionItem('Coupons', Icons.confirmation_number_outlined, theme.colorScheme.primary, onCouponsTap),
      _ActionItem('Reviews', Icons.rate_review_outlined, theme.colorScheme.primary, onReviewsTap),
      _ActionItem('Banners', Icons.view_carousel_outlined, theme.colorScheme.primary, onBannersTap),
      _ActionItem('Appearance', Icons.palette_outlined, theme.colorScheme.primary, onAppearanceTap),
      _ActionItem('Store Setup', Icons.rocket_launch_outlined, theme.colorScheme.primary, onOnboardingTap),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.1,
          ),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            final item = actions[index];
            return InkWell(
              onTap: item.onTap ?? () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${item.title} feature coming soon'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: Card(
                elevation: 0,
                color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(item.icon, color: item.color, size: 28),
                    const SizedBox(height: 8),
                    Text(
                      item.title,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ActionItem {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  _ActionItem(this.title, this.icon, this.color, this.onTap);
}
