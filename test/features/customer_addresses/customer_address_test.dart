import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wovzo_mobile/features/checkout/data/models/customer_address_model.dart';
import 'package:wovzo_mobile/features/customer_addresses/domain/repositories/customer_address_repository.dart';
import 'package:wovzo_mobile/features/customer_addresses/presentation/bloc/customer_address_cubit.dart';
import 'package:wovzo_mobile/features/customer_addresses/presentation/bloc/customer_address_state.dart';
import 'package:wovzo_mobile/features/customer_addresses/presentation/screens/address_book_screen.dart';

class _FakeAddressRepository implements CustomerAddressRepository {
  List<CustomerAddressModel> items;

  _FakeAddressRepository(this.items);

  @override
  Future<List<CustomerAddressModel>> getAddresses() async => items;

  @override
  Future<CustomerAddressModel> createAddress(Map<String, dynamic> data) async {
    final created = CustomerAddressModel(
      id: 'a${items.length + 1}',
      customerId: 'c1',
      label: data['label'] as String,
      fullName: data['fullName'] as String,
      phoneNumber: data['phoneNumber'] as String,
      line1: data['line1'] as String,
      city: data['city'] as String,
      state: data['state'] as String,
      pinCode: data['pinCode'] as String,
      isDefault: data['isDefault'] as bool? ?? false,
    );
    items = [...items, created];
    return created;
  }

  @override
  Future<CustomerAddressModel> updateAddress(String addressId, Map<String, dynamic> data) async => items.first;

  @override
  Future<void> deleteAddress(String addressId) async {
    items = items.where((a) => a.id != addressId).toList();
  }

  @override
  Future<CustomerAddressModel> setDefaultAddress(String addressId) async {
    items = items
        .map((a) => CustomerAddressModel(
              id: a.id,
              customerId: a.customerId,
              label: a.label,
              fullName: a.fullName,
              phoneNumber: a.phoneNumber,
              line1: a.line1,
              line2: a.line2,
              city: a.city,
              state: a.state,
              pinCode: a.pinCode,
              isDefault: a.id == addressId,
            ))
        .toList();
    return items.firstWhere((a) => a.id == addressId);
  }
}

void main() {
  test('CustomerAddressCubit supports CRUD and setDefaultAddress', () async {
    final repo = _FakeAddressRepository([
      const CustomerAddressModel(
        id: 'a1',
        customerId: 'c1',
        label: 'Home',
        fullName: 'Test Customer',
        phoneNumber: '9876543210',
        line1: '123 MG Road',
        city: 'Bengaluru',
        state: 'KA',
        pinCode: '560001',
        isDefault: true,
      ),
    ]);
    final cubit = CustomerAddressCubit(repository: repo);

    await cubit.loadAddresses();
    expect(cubit.state.status, CustomerAddressStatus.loaded);
    expect(cubit.state.addresses.length, 1);

    await cubit.createAddress({
      'label': 'Work',
      'fullName': 'Test Customer',
      'phoneNumber': '9876543210',
      'line1': '456 Tech Park',
      'city': 'Bengaluru',
      'state': 'KA',
      'pinCode': '560002',
      'isDefault': false,
    });
    expect(cubit.state.addresses.length, 2);

    await cubit.setDefaultAddress('a2');
    expect(cubit.state.addresses.firstWhere((a) => a.id == 'a2').isDefault, isTrue);

    await cubit.deleteAddress('a1');
    expect(cubit.state.addresses.length, 1);
  });

  testWidgets('AddressBookScreen renders addresses and Default badge', (tester) async {
    final repo = _FakeAddressRepository([
      const CustomerAddressModel(
        id: 'a1',
        customerId: 'c1',
        label: 'Home',
        fullName: 'Test Customer',
        phoneNumber: '9876543210',
        line1: '123 MG Road',
        city: 'Bengaluru',
        state: 'KA',
        pinCode: '560001',
        isDefault: true,
      ),
    ]);
    final cubit = CustomerAddressCubit(repository: repo);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const AddressBookScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);
    expect(find.text('Test Customer'), findsOneWidget);
  });
}
