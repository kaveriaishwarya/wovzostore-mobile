import 'package:flutter/material.dart';
import '../../../../core/auth/auth_role.dart';
import '../../data/models/promotion_model.dart';

bool canManagePromotions(AppRole? role) {
  return role == AppRole.admin ||
      role == AppRole.superAdmin ||
      role == AppRole.storeManager;
}

class PromotionStatusBadge extends StatelessWidget {
  final PromotionStatus status;

  const PromotionStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (bgColor, textColor) = switch (status) {
      PromotionStatus.draft => (const Color(0xFFF3F4F6), const Color(0xFF374151)),
      PromotionStatus.active => (const Color(0xFFECFDF5), const Color(0xFF047857)),
      PromotionStatus.expired => (const Color(0xFFFEE2E2), const Color(0xFFB91C1C)),
      PromotionStatus.depleted => (const Color(0xFFFFFBEB), const Color(0xFFB45309)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class PromotionTypeBadge extends StatelessWidget {
  final PromotionType type;

  const PromotionTypeBadge({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final isCoupon = type == PromotionType.couponCode;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isCoupon ? const Color(0xFFEFF6FF) : const Color(0xFFF5F3FF),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        type.label,
        style: TextStyle(
          color: isCoupon ? const Color(0xFF1D4ED8) : const Color(0xFF6D28D9),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
