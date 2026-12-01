import 'package:dio/dio.dart';
import '../../../checkout/data/models/customer_address_model.dart';

abstract class CustomerAddressRemoteDataSource {
  Future<List<CustomerAddressModel>> getAddresses();
  Future<CustomerAddressModel> createAddress(Map<String, dynamic> data);
  Future<CustomerAddressModel> updateAddress(String addressId, Map<String, dynamic> data);
  Future<void> deleteAddress(String addressId);
  Future<CustomerAddressModel> setDefaultAddress(String addressId);
}

class CustomerAddressRemoteDataSourceImpl implements CustomerAddressRemoteDataSource {
  final Dio _dio;

  CustomerAddressRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<List<CustomerAddressModel>> getAddresses() async {
    final response = await _dio.get('/api/v1/customers/my/addresses');
    final list = response.data as List<dynamic>;
    return list
        .map((item) => CustomerAddressModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<CustomerAddressModel> createAddress(Map<String, dynamic> data) async {
    final response = await _dio.post('/api/v1/customers/my/addresses', data: data);
    return CustomerAddressModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<CustomerAddressModel> updateAddress(String addressId, Map<String, dynamic> data) async {
    final response = await _dio.put('/api/v1/customers/my/addresses/$addressId', data: data);
    return CustomerAddressModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteAddress(String addressId) async {
    await _dio.delete('/api/v1/customers/my/addresses/$addressId');
  }

  @override
  Future<CustomerAddressModel> setDefaultAddress(String addressId) async {
    final response = await _dio.post('/api/v1/customers/my/addresses/$addressId/default');
    return CustomerAddressModel.fromJson(response.data as Map<String, dynamic>);
  }
}
