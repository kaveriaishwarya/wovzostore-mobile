import 'package:equatable/equatable.dart';

enum ReviewStatus {
  pending(0, 'Pending'),
  approved(1, 'Approved'),
  rejected(2, 'Rejected'),
  hidden(3, 'Hidden');

  final int value;
  final String label;
  const ReviewStatus(this.value, this.label);

  static ReviewStatus fromValue(dynamic value) {
    if (value is int) {
      return ReviewStatus.values.firstWhere(
        (s) => s.value == value,
        orElse: () => ReviewStatus.pending,
      );
    }
    if (value is String) {
      final asInt = int.tryParse(value);
      if (asInt != null) return fromValue(asInt);
      return ReviewStatus.values.firstWhere(
        (s) => s.label.toLowerCase() == value.toLowerCase(),
        orElse: () => ReviewStatus.pending,
      );
    }
    return ReviewStatus.pending;
  }
}

class ReviewImageModel extends Equatable {
  final String id;
  final String imageUrl;
  final int displayOrder;

  const ReviewImageModel({
    required this.id,
    required this.imageUrl,
    this.displayOrder = 0,
  });

  factory ReviewImageModel.fromJson(Map<String, dynamic> json) {
    return ReviewImageModel(
      id: json['id']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString() ?? '',
      displayOrder: (json['displayOrder'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [id, imageUrl, displayOrder];
}

class ReviewModel extends Equatable {
  final String id;
  final String productId;
  final String customerId;
  final String customerDisplayName;
  final int rating;
  final String title;
  final String reviewText;
  final ReviewStatus status;
  final bool isVerifiedPurchase;
  final int helpfulVotes;
  final int reportCount;
  final DateTime createdAtUtc;
  final DateTime? updatedAtUtc;
  final DateTime? approvedAtUtc;
  final DateTime? rejectedAtUtc;
  final DateTime? hiddenAtUtc;
  final List<ReviewImageModel> images;

  const ReviewModel({
    required this.id,
    required this.productId,
    required this.customerId,
    this.customerDisplayName = 'Verified Customer',
    required this.rating,
    required this.title,
    required this.reviewText,
    required this.status,
    this.isVerifiedPurchase = false,
    this.helpfulVotes = 0,
    this.reportCount = 0,
    required this.createdAtUtc,
    this.updatedAtUtc,
    this.approvedAtUtc,
    this.rejectedAtUtc,
    this.hiddenAtUtc,
    this.images = const [],
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id']?.toString() ?? '',
      productId: json['productId']?.toString() ?? '',
      customerId: json['customerId']?.toString() ?? '',
      customerDisplayName:
          json['customerDisplayName']?.toString() ?? 'Verified Customer',
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      reviewText: json['reviewText']?.toString() ?? '',
      status: ReviewStatus.fromValue(json['status']),
      isVerifiedPurchase: json['isVerifiedPurchase'] as bool? ?? false,
      helpfulVotes: (json['helpfulVotes'] as num?)?.toInt() ?? 0,
      reportCount: (json['reportCount'] as num?)?.toInt() ?? 0,
      createdAtUtc: DateTime.tryParse(json['createdAtUtc']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      updatedAtUtc: json['updatedAtUtc'] != null
          ? DateTime.tryParse(json['updatedAtUtc'].toString())
          : null,
      approvedAtUtc: json['approvedAtUtc'] != null
          ? DateTime.tryParse(json['approvedAtUtc'].toString())
          : null,
      rejectedAtUtc: json['rejectedAtUtc'] != null
          ? DateTime.tryParse(json['rejectedAtUtc'].toString())
          : null,
      hiddenAtUtc: json['hiddenAtUtc'] != null
          ? DateTime.tryParse(json['hiddenAtUtc'].toString())
          : null,
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => ReviewImageModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  @override
  List<Object?> get props => [
        id,
        productId,
        customerId,
        customerDisplayName,
        rating,
        title,
        reviewText,
        status,
        isVerifiedPurchase,
        helpfulVotes,
        reportCount,
        createdAtUtc,
        updatedAtUtc,
        approvedAtUtc,
        rejectedAtUtc,
        hiddenAtUtc,
        images,
      ];
}

class PagedReviewResult extends Equatable {
  final List<ReviewModel> data;
  final int page;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasPreviousPage;
  final bool hasNextPage;

  const PagedReviewResult({
    this.data = const [],
    this.page = 1,
    this.pageSize = 10,
    this.totalCount = 0,
    this.totalPages = 0,
    this.hasPreviousPage = false,
    this.hasNextPage = false,
  });

  factory PagedReviewResult.fromJson(Map<String, dynamic> json) {
    final rawList = (json['data'] as List<dynamic>?) ??
        (json['items'] as List<dynamic>?) ??
        const [];
    final pageNum =
        (json['page'] as num?)?.toInt() ?? (json['pageNumber'] as num?)?.toInt() ?? 1;
    final pSize = (json['pageSize'] as num?)?.toInt() ?? 10;
    final total = (json['totalCount'] as num?)?.toInt() ?? rawList.length;
    final pages = (json['totalPages'] as num?)?.toInt() ??
        (pSize > 0 ? (total / pSize).ceil() : 1);

    return PagedReviewResult(
      data: rawList
          .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      page: pageNum,
      pageSize: pSize,
      totalCount: total,
      totalPages: pages,
      hasPreviousPage: json['hasPreviousPage'] as bool? ?? pageNum > 1,
      hasNextPage: json['hasNextPage'] as bool? ?? pageNum < pages,
    );
  }

  @override
  List<Object?> get props => [
        data,
        page,
        pageSize,
        totalCount,
        totalPages,
        hasPreviousPage,
        hasNextPage,
      ];
}

class ReviewStatisticsModel extends Equatable {
  final double averageRating;
  final int reviewCount;
  final int fiveStarCount;
  final int fourStarCount;
  final int threeStarCount;
  final int twoStarCount;
  final int oneStarCount;
  final int verifiedPurchaseCount;
  final int approvedCount;
  final int pendingCount;
  final int rejectedCount;
  final int hiddenCount;

  const ReviewStatisticsModel({
    this.averageRating = 0,
    this.reviewCount = 0,
    this.fiveStarCount = 0,
    this.fourStarCount = 0,
    this.threeStarCount = 0,
    this.twoStarCount = 0,
    this.oneStarCount = 0,
    this.verifiedPurchaseCount = 0,
    this.approvedCount = 0,
    this.pendingCount = 0,
    this.rejectedCount = 0,
    this.hiddenCount = 0,
  });

  factory ReviewStatisticsModel.fromJson(Map<String, dynamic> json) {
    return ReviewStatisticsModel(
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      fiveStarCount: (json['fiveStarCount'] as num?)?.toInt() ?? 0,
      fourStarCount: (json['fourStarCount'] as num?)?.toInt() ?? 0,
      threeStarCount: (json['threeStarCount'] as num?)?.toInt() ?? 0,
      twoStarCount: (json['twoStarCount'] as num?)?.toInt() ?? 0,
      oneStarCount: (json['oneStarCount'] as num?)?.toInt() ?? 0,
      verifiedPurchaseCount:
          (json['verifiedPurchaseCount'] as num?)?.toInt() ?? 0,
      approvedCount: (json['approvedCount'] as num?)?.toInt() ?? 0,
      pendingCount: (json['pendingCount'] as num?)?.toInt() ?? 0,
      rejectedCount: (json['rejectedCount'] as num?)?.toInt() ?? 0,
      hiddenCount: (json['hiddenCount'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        averageRating,
        reviewCount,
        fiveStarCount,
        fourStarCount,
        threeStarCount,
        twoStarCount,
        oneStarCount,
        verifiedPurchaseCount,
        approvedCount,
        pendingCount,
        rejectedCount,
        hiddenCount,
      ];
}

class ReviewProductSummary extends Equatable {
  final String id;
  final String name;
  final String? imageUrl;

  const ReviewProductSummary({
    required this.id,
    required this.name,
    this.imageUrl,
  });

  factory ReviewProductSummary.fromJson(Map<String, dynamic> json) {
    return ReviewProductSummary(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown Product',
      imageUrl: json['primaryImageUrl']?.toString() ??
          json['imageUrl']?.toString(),
    );
  }

  @override
  List<Object?> get props => [id, name, imageUrl];
}
