import 'package:flutter/material.dart';
import '../../../../core/auth/auth_role.dart';
import '../../data/models/review_model.dart';

bool canModerateReviews(AppRole? role) {
  return role == AppRole.admin ||
      role == AppRole.superAdmin ||
      role == AppRole.storeManager;
}

class ReviewStatusBadge extends StatelessWidget {
  final ReviewStatus status;

  const ReviewStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (bgColor, textColor) = switch (status) {
      ReviewStatus.pending => (const Color(0xFFFFFBEB), const Color(0xFFB45309)),
      ReviewStatus.approved => (const Color(0xFFECFDF5), const Color(0xFF047857)),
      ReviewStatus.rejected => (const Color(0xFFFEF2F2), const Color(0xFFB91C1C)),
      ReviewStatus.hidden => (const Color(0xFFF3F4F6), const Color(0xFF374151)),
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

class StarRatingRow extends StatelessWidget {
  final int rating;
  final double size;

  const StarRatingRow({
    super.key,
    required this.rating,
    this.size = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final filled = index < rating;
        return Icon(
          filled ? Icons.star : Icons.star_border,
          size: size,
          color: filled ? const Color(0xFFF59E0B) : Colors.grey.shade400,
        );
      }),
    );
  }
}
