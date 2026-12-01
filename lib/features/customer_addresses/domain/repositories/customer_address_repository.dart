import '../../../checkout/data/models/customer_address_model.dart';

abstract class CustomerAddressRepository {
  Future<List<CustomerAddressModel>> getAddresses();
  Future<CustomerAddressModel> createAddress(Map<String, dynamic> data);
  Future<CustomerAddressModel> updateAddress(String addressId, Map<String, dynamic> data);
  Future<void> deleteAddress(String addressId);
  Future<CustomerAddressModel> setDefaultAddress(String addressId);
}
