import 'package:equatable/equatable.dart';

class PosSaleResultModel extends Equatable {
  final String orderId;
  final String orderNumber;
  final String? invoiceNumber;
  final String? paymentId;
  final String? paymentStatus;
  final String? orderStatus;
  final double subtotal;
  final double taxTotal;
  final double grandTotal;
  final int paymentMethod;
  final String paymentMethodName;
  final DateTime createdAt;

  const PosSaleResultModel({
    required this.orderId,
    required this.orderNumber,
    this.invoiceNumber,
    this.paymentId,
    this.paymentStatus,
    this.orderStatus,
    this.subtotal = 0.0,
    this.taxTotal = 0.0,
    required this.grandTotal,
    required this.paymentMethod,
    required this.paymentMethodName,
    required this.createdAt,
  });

  factory PosSaleResultModel.fromJson(
    Map<String, dynamic> json, {
    int? fallbackPaymentMethod,
  }) {
    return PosSaleResultModel(
      orderId: json['orderId'] as String? ?? json['id'] as String? ?? '',
      orderNumber: json['orderNumber'] as String? ?? '',
      invoiceNumber: json['invoiceNumber'] as String?,
      paymentId: json['paymentId'] as String?,
      paymentStatus: json['paymentStatus'] as String?,
      orderStatus: json['orderStatus'] as String?,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      taxTotal: (json['taxTotal'] as num?)?.toDouble() ?? 0.0,
      grandTotal: (json['grandTotal'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: json['paymentMethod'] as int? ?? fallbackPaymentMethod ?? 2,
      paymentMethodName: json['paymentMethodLabel'] as String? ??
          json['paymentMethodName'] as String? ??
          'Cash',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'orderNumber': orderNumber,
      'grandTotal': grandTotal,
      'paymentMethod': paymentMethod,
      'paymentMethodName': paymentMethodName,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        orderId,
        orderNumber,
        grandTotal,
        paymentMethod,
        paymentMethodName,
        createdAt,
      ];
}
