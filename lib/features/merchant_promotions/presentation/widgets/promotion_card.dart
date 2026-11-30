import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/promotion_model.dart';
import 'promotion_status_badge.dart';

class PromotionCard extends StatelessWidget {
  final PromotionModel promotion;
  final VoidCallback onTap;

  const PromotionCard({
    super.key,
    required this.promotion,
    required this.onTap,
  });

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'No limit';
    return DateFormat('MMM d, y').format(dt.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final usageText = promotion.usageLimit != null
        ? '${promotion.usageCount}/${promotion.usageLimit} used'
        : '${promotion.usageCount} used';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.3)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                promotion.promotionCode,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'monospace',
                                  letterSpacing: 0.5,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            PromotionTypeBadge(type: promotion.promotionType),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          promotion.name,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  PromotionStatusBadge(status: promotion.status),
                ],
              ),
              if (promotion.description != null &&
                  promotion.description!.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  promotion.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  _InfoChip(
                    icon: Icons.local_offer_outlined,
                    label: promotion.formattedDiscount,
                    highlight: true,
                  ),
                  if (promotion.minimumOrderAmount > 0)
                    _InfoChip(
                      icon: Icons.shopping_cart_outlined,
                      label:
                          'Min \u20B9${promotion.minimumOrderAmount.toStringAsFixed(0)}',
                    ),
                  if (promotion.maximumDiscountAmount != null)
                    _InfoChip(
                      icon: Icons.vertical_align_top,
                      label:
                          'Cap \u20B9${promotion.maximumDiscountAmount!.toStringAsFixed(0)}',
                    ),
                  _InfoChip(
                    icon: Icons.people_outline,
                    label: usageText,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Divider(height: 1, color: theme.dividerColor.withValues(alpha: 0.2)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Starts: ${_formatDate(promotion.startsAtUtc)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    'Ends: ${_formatDate(promotion.endsAtUtc)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool highlight;

  const _InfoChip({
    required this.icon,
    required this.label,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = highlight
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: color,
            fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
