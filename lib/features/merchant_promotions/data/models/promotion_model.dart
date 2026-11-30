import 'package:equatable/equatable.dart';

enum PromotionStatus {
  draft(1, 'Draft'),
  active(2, 'Active'),
  expired(3, 'Expired'),
  depleted(4, 'Depleted');

  final int value;
  final String label;
  const PromotionStatus(this.value, this.label);

  static PromotionStatus fromValue(int? value) {
    return PromotionStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => PromotionStatus.draft,
    );
  }
}

enum PromotionType {
  couponCode(1, 'Coupon Code'),
  automatic(2, 'Automatic');

  final int value;
  final String label;
  const PromotionType(this.value, this.label);

  static PromotionType fromValue(int? value) {
    return PromotionType.values.firstWhere(
      (t) => t.value == value,
      orElse: () => PromotionType.couponCode,
    );
  }
}

enum DiscountType {
  percentage(1, 'Percentage'),
  flat(2, 'Flat Amount'),
  freeShipping(3, 'Free Shipping');

  final int value;
  final String label;
  const DiscountType(this.value, this.label);

  static DiscountType fromValue(int? value) {
    return DiscountType.values.firstWhere(
      (d) => d.value == value,
      orElse: () => DiscountType.percentage,
    );
  }
}

class PromotionModel extends Equatable {
  final String id;
  final String promotionCode;
  final String name;
  final String? description;
  final PromotionType promotionType;
  final String promotionTypeName;
  final DiscountType discountType;
  final String discountTypeName;
  final double discountValue;
  final double? maximumDiscountAmount;
  final double minimumOrderAmount;
  final int? usageLimit;
  final int usageCount;
  final int priority;
  final bool stackable;
  final PromotionStatus status;
  final String statusName;
  final DateTime? startsAtUtc;
  final DateTime? endsAtUtc;
  final List<String> applicableProducts;
  final List<String> applicableCategories;
  final List<String> applicableCustomerGroups;

  const PromotionModel({
    required this.id,
    required this.promotionCode,
    required this.name,
    this.description,
    required this.promotionType,
    required this.promotionTypeName,
    required this.discountType,
    required this.discountTypeName,
    required this.discountValue,
    this.maximumDiscountAmount,
    this.minimumOrderAmount = 0,
    this.usageLimit,
    this.usageCount = 0,
    this.priority = 0,
    this.stackable = false,
    required this.status,
    required this.statusName,
    this.startsAtUtc,
    this.endsAtUtc,
    this.applicableProducts = const [],
    this.applicableCategories = const [],
    this.applicableCustomerGroups = const [],
  });

  bool get isCoupon => promotionType == PromotionType.couponCode;

  String get formattedDiscount {
    switch (discountType) {
      case DiscountType.freeShipping:
        return 'Free Shipping';
      case DiscountType.percentage:
        final formatted = discountValue == discountValue.roundToDouble()
            ? discountValue.toInt().toString()
            : discountValue.toStringAsFixed(2);
        return '$formatted%';
      case DiscountType.flat:
        final formatted = discountValue == discountValue.roundToDouble()
            ? discountValue.toInt().toString()
            : discountValue.toStringAsFixed(2);
        return '\u20B9$formatted';
    }
  }

  factory PromotionModel.fromJson(Map<String, dynamic> json) {
    final promoType = PromotionType.fromValue(json['promotionType'] as int?);
    final discType = DiscountType.fromValue(json['discountType'] as int?);
    final promoStatus = PromotionStatus.fromValue(json['status'] as int?);

    return PromotionModel(
      id: json['id']?.toString() ?? '',
      promotionCode: json['promotionCode']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      promotionType: promoType,
      promotionTypeName:
          json['promotionTypeName']?.toString() ?? promoType.label,
      discountType: discType,
      discountTypeName:
          json['discountTypeName']?.toString() ?? discType.label,
      discountValue: (json['discountValue'] as num?)?.toDouble() ?? 0.0,
      maximumDiscountAmount:
          (json['maximumDiscountAmount'] as num?)?.toDouble(),
      minimumOrderAmount:
          (json['minimumOrderAmount'] as num?)?.toDouble() ?? 0.0,
      usageLimit: (json['usageLimit'] as num?)?.toInt(),
      usageCount: (json['usageCount'] as num?)?.toInt() ?? 0,
      priority: (json['priority'] as num?)?.toInt() ?? 0,
      stackable: json['stackable'] as bool? ?? false,
      status: promoStatus,
      statusName: json['statusName']?.toString() ?? promoStatus.label,
      startsAtUtc: json['startsAtUtc'] != null
          ? DateTime.tryParse(json['startsAtUtc'].toString())
          : null,
      endsAtUtc: json['endsAtUtc'] != null
          ? DateTime.tryParse(json['endsAtUtc'].toString())
          : null,
      applicableProducts: (json['applicableProducts'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      applicableCategories: (json['applicableCategories'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      applicableCustomerGroups:
          (json['applicableCustomerGroups'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'promotionCode': promotionCode,
      'name': name,
      'description': description,
      'promotionType': promotionType.value,
      'promotionTypeName': promotionTypeName,
      'discountType': discountType.value,
      'discountTypeName': discountTypeName,
      'discountValue': discountValue,
      'maximumDiscountAmount': maximumDiscountAmount,
      'minimumOrderAmount': minimumOrderAmount,
      'usageLimit': usageLimit,
      'usageCount': usageCount,
      'priority': priority,
      'stackable': stackable,
      'status': status.value,
      'statusName': statusName,
      'startsAtUtc': startsAtUtc?.toUtc().toIso8601String(),
      'endsAtUtc': endsAtUtc?.toUtc().toIso8601String(),
      'applicableProducts': applicableProducts,
      'applicableCategories': applicableCategories,
      'applicableCustomerGroups': applicableCustomerGroups,
    };
  }

  @override
  List<Object?> get props => [
        id,
        promotionCode,
        name,
        description,
        promotionType,
        discountType,
        discountValue,
        maximumDiscountAmount,
        minimumOrderAmount,
        usageLimit,
        usageCount,
        priority,
        stackable,
        status,
        startsAtUtc,
        endsAtUtc,
        applicableProducts,
        applicableCategories,
        applicableCustomerGroups,
      ];
}

class CreatePromotionRequest extends Equatable {
  final String promotionCode;
  final String name;
  final String? description;
  final PromotionType promotionType;
  final DiscountType discountType;
  final double discountValue;
  final double? maximumDiscountAmount;
  final double minimumOrderAmount;
  final int? usageLimit;
  final DateTime? startsAtUtc;
  final DateTime? endsAtUtc;
  final int priority;
  final bool stackable;
  final List<String>? applicableCustomerGroups;
  final List<String>? applicableCategories;
  final List<String>? applicableProducts;

  const CreatePromotionRequest({
    required this.promotionCode,
    required this.name,
    this.description,
    required this.promotionType,
    required this.discountType,
    required this.discountValue,
    this.maximumDiscountAmount,
    this.minimumOrderAmount = 0,
    this.usageLimit,
    this.startsAtUtc,
    this.endsAtUtc,
    this.priority = 0,
    this.stackable = false,
    this.applicableCustomerGroups,
    this.applicableCategories,
    this.applicableProducts,
  });

  Map<String, dynamic> toJson() {
    return {
      'promotionCode': promotionCode.trim().toUpperCase(),
      'name': name.trim(),
      'description':
          description != null && description!.trim().isNotEmpty
              ? description!.trim()
              : null,
      'promotionType': promotionType.value,
      'discountType': discountType.value,
      'discountValue':
          discountType == DiscountType.freeShipping ? 0 : discountValue,
      'maximumDiscountAmount': maximumDiscountAmount,
      'minimumOrderAmount': minimumOrderAmount,
      'usageLimit': usageLimit,
      'startsAtUtc': startsAtUtc?.toUtc().toIso8601String(),
      'endsAtUtc': endsAtUtc?.toUtc().toIso8601String(),
      'priority': priority,
      'stackable': stackable,
      'applicableCustomerGroups':
          applicableCustomerGroups != null &&
                  applicableCustomerGroups!.isNotEmpty
              ? applicableCustomerGroups
              : null,
      'applicableCategories':
          applicableCategories != null && applicableCategories!.isNotEmpty
              ? applicableCategories
              : null,
      'applicableProducts':
          applicableProducts != null && applicableProducts!.isNotEmpty
              ? applicableProducts
              : null,
    };
  }

  @override
  List<Object?> get props => [
        promotionCode,
        name,
        description,
        promotionType,
        discountType,
        discountValue,
        maximumDiscountAmount,
        minimumOrderAmount,
        usageLimit,
        startsAtUtc,
        endsAtUtc,
        priority,
        stackable,
        applicableCustomerGroups,
        applicableCategories,
        applicableProducts,
      ];
}

class UpdatePromotionRequest extends Equatable {
  final String name;
  final String? description;
  final double minimumOrderAmount;
  final double? maximumDiscountAmount;
  final int? usageLimit;
  final DateTime? startsAtUtc;
  final DateTime? endsAtUtc;
  final int priority;
  final bool stackable;

  const UpdatePromotionRequest({
    required this.name,
    this.description,
    this.minimumOrderAmount = 0,
    this.maximumDiscountAmount,
    this.usageLimit,
    this.startsAtUtc,
    this.endsAtUtc,
    this.priority = 0,
    this.stackable = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name.trim(),
      'description':
          description != null && description!.trim().isNotEmpty
              ? description!.trim()
              : null,
      'minimumOrderAmount': minimumOrderAmount,
      'maximumDiscountAmount': maximumDiscountAmount,
      'usageLimit': usageLimit,
      'startsAtUtc': startsAtUtc?.toUtc().toIso8601String(),
      'endsAtUtc': endsAtUtc?.toUtc().toIso8601String(),
      'priority': priority,
      'stackable': stackable,
    };
  }

  @override
  List<Object?> get props => [
        name,
        description,
        minimumOrderAmount,
        maximumDiscountAmount,
        usageLimit,
        startsAtUtc,
        endsAtUtc,
        priority,
        stackable,
      ];
}
