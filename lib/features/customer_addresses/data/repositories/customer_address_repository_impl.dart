import '../../../checkout/data/models/customer_address_model.dart';
import '../../domain/repositories/customer_address_repository.dart';
import '../datasources/customer_address_remote_datasource.dart';

class CustomerAddressRepositoryImpl implements CustomerAddressRepository {
  final CustomerAddressRemoteDataSource _remoteDataSource;

  CustomerAddressRepositoryImpl({required CustomerAddressRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Future<List<CustomerAddressModel>> getAddresses() => _remoteDataSource.getAddresses();

  @override
  Future<CustomerAddressModel> createAddress(Map<String, dynamic> data) =>
      _remoteDataSource.createAddress(data);

  @override
  Future<CustomerAddressModel> updateAddress(String addressId, Map<String, dynamic> data) =>
      _remoteDataSource.updateAddress(addressId, data);

  @override
  Future<void> deleteAddress(String addressId) => _remoteDataSource.deleteAddress(addressId);

  @override
  Future<CustomerAddressModel> setDefaultAddress(String addressId) =>
      _remoteDataSource.setDefaultAddress(addressId);
}
