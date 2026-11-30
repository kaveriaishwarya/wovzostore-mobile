import 'package:equatable/equatable.dart';
import '../../data/models/support_ticket_models.dart';

enum MerchantSupportDetailStatus {
  initial,
  loading,
  loaded,
  submitting,
  error,
}

class MerchantSupportDetailState extends Equatable {
  final MerchantSupportDetailStatus status;
  final SupportTicketDetailModel? ticket;
  final String? errorMessage;
  final String? actionMessage;

  const MerchantSupportDetailState({
    this.status = MerchantSupportDetailStatus.initial,
    this.ticket,
    this.errorMessage,
    this.actionMessage,
  });

  bool get isLoading => status == MerchantSupportDetailStatus.loading;
  bool get isSubmitting => status == MerchantSupportDetailStatus.submitting;
  bool get isError => status == MerchantSupportDetailStatus.error;

  MerchantSupportDetailState copyWith({
    MerchantSupportDetailStatus? status,
    SupportTicketDetailModel? ticket,
    String? errorMessage,
    bool clearError = false,
    String? actionMessage,
    bool clearActionMessage = false,
  }) {
    return MerchantSupportDetailState(
      status: status ?? this.status,
      ticket: ticket ?? this.ticket,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      actionMessage:
          clearActionMessage ? null : (actionMessage ?? this.actionMessage),
    );
  }

  @override
  List<Object?> get props => [status, ticket, errorMessage, actionMessage];
}
