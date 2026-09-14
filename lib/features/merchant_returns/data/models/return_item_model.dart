import 'package:equatable/equatable.dart';

enum ReturnReason {
  damaged,
  wrongItem,
  missingParts,
  defective,
  notAsDescribed,
  changedMind,
  other,
  unknown
}

class ReturnItemModel extends Equatable {
  final String orderItemId;
  final String productId;
  final String? variantId;
  final int quantity;
  final double unitPrice;
  final ReturnReason reason;
  final String condition;

  const ReturnItemModel({
    required this.orderItemId,
    required this.productId,
    this.variantId,
    required this.quantity,
    required this.unitPrice,
    required this.reason,
    required this.condition,
  });

  factory ReturnItemModel.fromJson(Map<String, dynamic> json) {
    return ReturnItemModel(
      orderItemId: json['orderItemId'] as String,
      productId: json['productId'] as String,
      variantId: json['variantId'] as String?,
      quantity: json['quantity'] as int,
      unitPrice: (json['unitPrice'] as num).toDouble(),
      reason: _parseReason(json['reason']),
      condition: json['condition'] as String? ?? '',
    );
  }

  static ReturnReason _parseReason(dynamic reasonValue) {
    if (reasonValue is int) {
      switch (reasonValue) {
        case 1: return ReturnReason.damaged;
        case 2: return ReturnReason.wrongItem;
        case 3: return ReturnReason.missingParts;
        case 4: return ReturnReason.defective;
        case 5: return ReturnReason.notAsDescribed;
        case 6: return ReturnReason.changedMind;
        case 7: return ReturnReason.other;
      }
    }
    return ReturnReason.unknown;
  }

  @override
  List<Object?> get props => [
        orderItemId,
        productId,
        variantId,
        quantity,
        unitPrice,
        reason,
        condition,
      ];
}
