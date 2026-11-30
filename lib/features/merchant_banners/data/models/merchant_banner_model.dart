import 'package:equatable/equatable.dart';

enum BannerLinkType {
  none(0, 'None'),
  product(1, 'Product'),
  category(2, 'Category'),
  externalUrl(3, 'External URL');

  final int value;
  final String label;
  const BannerLinkType(this.value, this.label);

  static BannerLinkType fromValue(dynamic value) {
    if (value is int) {
      return BannerLinkType.values.firstWhere(
        (t) => t.value == value,
        orElse: () => BannerLinkType.none,
      );
    }
    if (value is String) {
      final asInt = int.tryParse(value);
      if (asInt != null) return fromValue(asInt);
      return BannerLinkType.values.firstWhere(
        (t) => t.name.toLowerCase() == value.toLowerCase() ||
            t.label.toLowerCase() == value.toLowerCase(),
        orElse: () => BannerLinkType.none,
      );
    }
    return BannerLinkType.none;
  }
}

class MerchantBannerModel extends Equatable {
  final String id;
  final String title;
  final String imageUrl;
  final BannerLinkType linkType;
  final String? linkValue;
  final int sortOrder;
  final bool isActive;
  final DateTime? validFrom;
  final DateTime? validUntil;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const MerchantBannerModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    this.linkType = BannerLinkType.none,
    this.linkValue,
    this.sortOrder = 0,
    this.isActive = true,
    this.validFrom,
    this.validUntil,
    this.createdAt,
    this.updatedAt,
  });

  factory MerchantBannerModel.fromJson(Map<String, dynamic> json) {
    return MerchantBannerModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString() ?? '',
      linkType: BannerLinkType.fromValue(json['linkType']),
      linkValue: json['linkValue']?.toString(),
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] as bool? ?? true,
      validFrom: json['validFrom'] != null
          ? DateTime.tryParse(json['validFrom'].toString())
          : null,
      validUntil: json['validUntil'] != null
          ? DateTime.tryParse(json['validUntil'].toString())
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'imageUrl': imageUrl,
      'linkType': linkType.value,
      'linkValue': linkValue,
      'sortOrder': sortOrder,
      'isActive': isActive,
      'validFrom': validFrom?.toUtc().toIso8601String(),
      'validUntil': validUntil?.toUtc().toIso8601String(),
      'createdAt': createdAt?.toUtc().toIso8601String(),
      'updatedAt': updatedAt?.toUtc().toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        title,
        imageUrl,
        linkType,
        linkValue,
        sortOrder,
        isActive,
        validFrom,
        validUntil,
        createdAt,
        updatedAt,
      ];
}

class CreateBannerRequest extends Equatable {
  final String title;
  final String imageUrl;
  final BannerLinkType linkType;
  final String? linkValue;
  final int sortOrder;
  final DateTime? validFrom;
  final DateTime? validUntil;

  const CreateBannerRequest({
    required this.title,
    required this.imageUrl,
    this.linkType = BannerLinkType.none,
    this.linkValue,
    this.sortOrder = 0,
    this.validFrom,
    this.validUntil,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title.trim(),
      'imageUrl': imageUrl.trim(),
      'linkType': linkType.value,
      'linkValue': linkType == BannerLinkType.none ||
              linkValue == null ||
              linkValue!.trim().isEmpty
          ? null
          : linkValue!.trim(),
      'sortOrder': sortOrder,
      'validFrom': validFrom?.toUtc().toIso8601String(),
      'validUntil': validUntil?.toUtc().toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        title,
        imageUrl,
        linkType,
        linkValue,
        sortOrder,
        validFrom,
        validUntil,
      ];
}

class UpdateBannerRequest extends Equatable {
  final String id;
  final String title;
  final String imageUrl;
  final BannerLinkType linkType;
  final String? linkValue;
  final int sortOrder;
  final DateTime? validFrom;
  final DateTime? validUntil;

  const UpdateBannerRequest({
    required this.id,
    required this.title,
    required this.imageUrl,
    this.linkType = BannerLinkType.none,
    this.linkValue,
    this.sortOrder = 0,
    this.validFrom,
    this.validUntil,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title.trim(),
      'imageUrl': imageUrl.trim(),
      'linkType': linkType.value,
      'linkValue': linkType == BannerLinkType.none ||
              linkValue == null ||
              linkValue!.trim().isEmpty
          ? null
          : linkValue!.trim(),
      'sortOrder': sortOrder,
      'validFrom': validFrom?.toUtc().toIso8601String(),
      'validUntil': validUntil?.toUtc().toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        title,
        imageUrl,
        linkType,
        linkValue,
        sortOrder,
        validFrom,
        validUntil,
      ];
}
