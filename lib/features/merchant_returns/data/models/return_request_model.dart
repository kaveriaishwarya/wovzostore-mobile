import 'package:equatable/equatable.dart';
import '../../../../features/merchant_orders/data/models/return_summary_model.dart';
import 'return_item_model.dart';

enum RefundMethod {
  originalPayment,
  storeCredit,
  bankTransfer,
  wallet,
  unknown
}

class ReturnRequestModel extends Equatable {
  final String id;
  final String returnNumber;
  final String orderId;
  final String customerId;
  final String? shipmentId;
  final String customerComments;
  final String internalNotes;
  final ReturnStatus returnStatus;
  final RefundStatus refundStatus;
  final DateTime requestedAtUtc;
  final DateTime? approvedAtUtc;
  final DateTime? rejectedAtUtc;
  final DateTime? receivedAtUtc;
  final DateTime? refundedAtUtc;
  final double? refundAmount;
  final RefundMethod? refundMethod;
  final String? trackingNumber;
  final List<ReturnItemModel> items;
  final double? totalRefundable;

  const ReturnRequestModel({
    required this.id,
    required this.returnNumber,
    required this.orderId,
    required this.customerId,
    this.shipmentId,
    required this.customerComments,
    required this.internalNotes,
    required this.returnStatus,
    required this.refundStatus,
    required this.requestedAtUtc,
    this.approvedAtUtc,
    this.rejectedAtUtc,
    this.receivedAtUtc,
    this.refundedAtUtc,
    this.refundAmount,
    this.refundMethod,
    this.trackingNumber,
    required this.items,
    this.totalRefundable,
  });

  factory ReturnRequestModel.fromJson(Map<String, dynamic> json) {
    return ReturnRequestModel(
      id: json['id'] as String,
      returnNumber: json['returnNumber'] as String,
      orderId: json['orderId'] as String,
      customerId: json['customerId'] as String,
      shipmentId: json['shipmentId'] as String?,
      customerComments: json['customerComments'] as String? ?? '',
      internalNotes: json['internalNotes'] as String? ?? '',
      returnStatus: _parseReturnStatus(json['returnStatus']),
      refundStatus: _parseRefundStatus(json['refundStatus']),
      requestedAtUtc: DateTime.parse(json['requestedAtUtc'] as String),
      approvedAtUtc: json['approvedAtUtc'] != null ? DateTime.parse(json['approvedAtUtc'] as String) : null,
      rejectedAtUtc: json['rejectedAtUtc'] != null ? DateTime.parse(json['rejectedAtUtc'] as String) : null,
      receivedAtUtc: json['receivedAtUtc'] != null ? DateTime.parse(json['receivedAtUtc'] as String) : null,
      refundedAtUtc: json['refundedAtUtc'] != null ? DateTime.parse(json['refundedAtUtc'] as String) : null,
      refundAmount: json['refundAmount'] != null ? (json['refundAmount'] as num).toDouble() : null,
      refundMethod: _parseRefundMethod(json['refundMethod']),
      trackingNumber: json['trackingNumber'] as String?,
      items: (json['items'] as List<dynamic>?)?.map((i) => ReturnItemModel.fromJson(i as Map<String, dynamic>)).toList() ?? [],
      totalRefundable: json['totalRefundable'] != null ? (json['totalRefundable'] as num).toDouble() : null,
    );
  }

  static ReturnStatus _parseReturnStatus(dynamic status) {
    if (status is int) {
      switch (status) {
        case 1: return ReturnStatus.returnRequested;
        case 2: return ReturnStatus.returnApproved;
        case 3: return ReturnStatus.returnRejected;
        case 4: return ReturnStatus.returnReceived;
        case 5: return ReturnStatus.refundPending;
        case 6: return ReturnStatus.refundCompleted;
        case 7: return ReturnStatus.returnCancelled;
      }
    }
    return ReturnStatus.unknown;
  }

  static RefundStatus _parseRefundStatus(dynamic status) {
    if (status is int) {
      switch (status) {
        case 0: return RefundStatus.notInitiated;
        case 1: return RefundStatus.pending;
        case 2: return RefundStatus.completed;
        case 3: return RefundStatus.failed;
      }
    }
    return RefundStatus.unknown;
  }

  static RefundMethod? _parseRefundMethod(dynamic method) {
    if (method == null) return null;
    if (method is int) {
      switch (method) {
        case 1: return RefundMethod.originalPayment;
        case 2: return RefundMethod.storeCredit;
        case 3: return RefundMethod.bankTransfer;
        case 4: return RefundMethod.wallet;
      }
    }
    return RefundMethod.unknown;
  }

  @override
  List<Object?> get props => [
        id,
        returnNumber,
        orderId,
        customerId,
        shipmentId,
        customerComments,
        internalNotes,
        returnStatus,
        refundStatus,
        requestedAtUtc,
        approvedAtUtc,
        rejectedAtUtc,
        receivedAtUtc,
        refundedAtUtc,
        refundAmount,
        refundMethod,
        trackingNumber,
        items,
        totalRefundable,
      ];
}
