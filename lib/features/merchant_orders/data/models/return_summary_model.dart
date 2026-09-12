import 'package:equatable/equatable.dart';

enum ReturnStatus {
  returnRequested,
  returnApproved,
  returnRejected,
  returnReceived,
  refundPending,
  refundCompleted,
  returnCancelled,
  unknown
}

enum RefundStatus {
  notInitiated,
  pending,
  completed,
  failed,
  unknown
}

class ReturnSummaryModel extends Equatable {
  final String id;
  final String returnNumber;
  final String orderId;
  final String customerId;
  final ReturnStatus returnStatus;
  final RefundStatus refundStatus;
  final DateTime requestedAtUtc;

  const ReturnSummaryModel({
    required this.id,
    required this.returnNumber,
    required this.orderId,
    required this.customerId,
    required this.returnStatus,
    required this.refundStatus,
    required this.requestedAtUtc,
  });

  factory ReturnSummaryModel.fromJson(Map<String, dynamic> json) {
    return ReturnSummaryModel(
      id: json['id'] as String,
      returnNumber: json['returnNumber'] as String,
      orderId: json['orderId'] as String,
      customerId: json['customerId'] as String,
      returnStatus: _parseReturnStatus(json['returnStatus']),
      refundStatus: _parseRefundStatus(json['refundStatus']),
      requestedAtUtc: DateTime.parse(json['requestedAtUtc'] as String),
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
        default: return ReturnStatus.unknown;
      }
    }
    return ReturnStatus.unknown;
  }

  static RefundStatus _parseRefundStatus(dynamic status) {
    if (status is int) {
      switch (status) {
        case 0: return RefundStatus.notInitiated; // None
        case 1: return RefundStatus.pending;
        case 2: return RefundStatus.completed;
        case 3: return RefundStatus.failed;
        default: return RefundStatus.unknown;
      }
    }
    return RefundStatus.unknown;
  }

  @override
  List<Object?> get props => [
        id,
        returnNumber,
        orderId,
        customerId,
        returnStatus,
        refundStatus,
        requestedAtUtc,
      ];
}
