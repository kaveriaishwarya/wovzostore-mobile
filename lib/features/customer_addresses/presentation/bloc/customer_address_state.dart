import 'package:equatable/equatable.dart';
import '../../../checkout/data/models/customer_address_model.dart';

enum CustomerAddressStatus { initial, loading, loaded, submitting, error }

class CustomerAddressState extends Equatable {
  final CustomerAddressStatus status;
  final List<CustomerAddressModel> addresses;
  final String? errorMessage;

  const CustomerAddressState({
    this.status = CustomerAddressStatus.initial,
    this.addresses = const [],
    this.errorMessage,
  });

  CustomerAddressState copyWith({
    CustomerAddressStatus? status,
    List<CustomerAddressModel>? addresses,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CustomerAddressState(
      status: status ?? this.status,
      addresses: addresses ?? this.addresses,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, addresses, errorMessage];
}
