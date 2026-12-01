import 'package:equatable/equatable.dart';

enum CustomerOrderDetailStatus { initial, loading, loaded, submitting, error }

class CustomerOrderDetailState extends Equatable {
  final CustomerOrderDetailStatus status;
  final Map<String, dynamic>? order;
  final List<Map<String, dynamic>> shipments;
  final List<Map<String, dynamic>> returns;
  final String? invoiceHtml;
  final String? errorMessage;

  const CustomerOrderDetailState({
    this.status = CustomerOrderDetailStatus.initial,
    this.order,
    this.shipments = const [],
    this.returns = const [],
    this.invoiceHtml,
    this.errorMessage,
  });

  CustomerOrderDetailState copyWith({
    CustomerOrderDetailStatus? status,
    Map<String, dynamic>? order,
    List<Map<String, dynamic>>? shipments,
    List<Map<String, dynamic>>? returns,
    String? invoiceHtml,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CustomerOrderDetailState(
      status: status ?? this.status,
      order: order ?? this.order,
      shipments: shipments ?? this.shipments,
      returns: returns ?? this.returns,
      invoiceHtml: invoiceHtml ?? this.invoiceHtml,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, order, shipments, returns, invoiceHtml, errorMessage];
}
