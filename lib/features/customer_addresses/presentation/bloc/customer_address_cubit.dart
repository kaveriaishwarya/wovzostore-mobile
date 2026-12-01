import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/repositories/customer_address_repository.dart';
import 'customer_address_state.dart';

class CustomerAddressCubit extends Cubit<CustomerAddressState> {
  final CustomerAddressRepository _repository;

  CustomerAddressCubit({required CustomerAddressRepository repository})
      : _repository = repository,
        super(const CustomerAddressState());

  Future<void> loadAddresses() async {
    emit(state.copyWith(status: CustomerAddressStatus.loading, clearError: true));
    try {
      final addresses = await _repository.getAddresses();
      emit(state.copyWith(status: CustomerAddressStatus.loaded, addresses: addresses));
    } on ApiException catch (e) {
      emit(state.copyWith(status: CustomerAddressStatus.error, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(status: CustomerAddressStatus.error, errorMessage: e.toString()));
    }
  }

  Future<bool> createAddress(Map<String, dynamic> data) async {
    emit(state.copyWith(status: CustomerAddressStatus.submitting, clearError: true));
    try {
      await _repository.createAddress(data);
      final addresses = await _repository.getAddresses();
      emit(state.copyWith(status: CustomerAddressStatus.loaded, addresses: addresses));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(status: CustomerAddressStatus.error, errorMessage: e.message));
      return false;
    } catch (e) {
      emit(state.copyWith(status: CustomerAddressStatus.error, errorMessage: e.toString()));
      return false;
    }
  }

  Future<bool> updateAddress(String addressId, Map<String, dynamic> data) async {
    emit(state.copyWith(status: CustomerAddressStatus.submitting, clearError: true));
    try {
      await _repository.updateAddress(addressId, data);
      final addresses = await _repository.getAddresses();
      emit(state.copyWith(status: CustomerAddressStatus.loaded, addresses: addresses));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(status: CustomerAddressStatus.error, errorMessage: e.message));
      return false;
    } catch (e) {
      emit(state.copyWith(status: CustomerAddressStatus.error, errorMessage: e.toString()));
      return false;
    }
  }

  Future<bool> deleteAddress(String addressId) async {
    emit(state.copyWith(status: CustomerAddressStatus.submitting, clearError: true));
    try {
      await _repository.deleteAddress(addressId);
      final addresses = await _repository.getAddresses();
      emit(state.copyWith(status: CustomerAddressStatus.loaded, addresses: addresses));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(status: CustomerAddressStatus.error, errorMessage: e.message));
      return false;
    } catch (e) {
      emit(state.copyWith(status: CustomerAddressStatus.error, errorMessage: e.toString()));
      return false;
    }
  }

  Future<bool> setDefaultAddress(String addressId) async {
    emit(state.copyWith(status: CustomerAddressStatus.submitting, clearError: true));
    try {
      await _repository.setDefaultAddress(addressId);
      final addresses = await _repository.getAddresses();
      emit(state.copyWith(status: CustomerAddressStatus.loaded, addresses: addresses));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(status: CustomerAddressStatus.error, errorMessage: e.message));
      return false;
    } catch (e) {
      emit(state.copyWith(status: CustomerAddressStatus.error, errorMessage: e.toString()));
      return false;
    }
  }
}
