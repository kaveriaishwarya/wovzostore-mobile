import 'package:flutter/material.dart';
import '../../../../core/auth/auth_role.dart';
import '../../data/models/merchant_banner_model.dart';

bool canManageBanners(AppRole? role) {
  return role == AppRole.admin ||
      role == AppRole.superAdmin ||
      role == AppRole.storeManager;
}

class BannerStatusBadge extends StatelessWidget {
  final bool isActive;

  const BannerStatusBadge({super.key, required this.isActive});

  @override
  Widget build(BuildContext context) {
    final bgColor = isActive ? const Color(0xFFECFDF5) : const Color(0xFFF3F4F6);
    final textColor =
        isActive ? const Color(0xFF047857) : const Color(0xFF374151);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class BannerLinkTypeBadge extends StatelessWidget {
  final BannerLinkType linkType;

  const BannerLinkTypeBadge({super.key, required this.linkType});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        linkType.label,
        style: const TextStyle(
          color: Color(0xFF1D4ED8),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
