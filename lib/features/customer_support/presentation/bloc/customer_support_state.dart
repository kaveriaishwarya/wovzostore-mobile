import 'package:equatable/equatable.dart';
import '../../../merchant_support/data/models/support_ticket_models.dart';

enum CustomerSupportStatus { initial, loading, loaded, submitting, error }

class CustomerSupportState extends Equatable {
  final CustomerSupportStatus status;
  final List<SupportTicketSummaryModel> tickets;
  final SupportTicketDetailModel? selectedTicket;
  final String? errorMessage;

  const CustomerSupportState({
    this.status = CustomerSupportStatus.initial,
    this.tickets = const [],
    this.selectedTicket,
    this.errorMessage,
  });

  CustomerSupportState copyWith({
    CustomerSupportStatus? status,
    List<SupportTicketSummaryModel>? tickets,
    SupportTicketDetailModel? selectedTicket,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CustomerSupportState(
      status: status ?? this.status,
      tickets: tickets ?? this.tickets,
      selectedTicket: selectedTicket ?? this.selectedTicket,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, tickets, selectedTicket, errorMessage];
}
