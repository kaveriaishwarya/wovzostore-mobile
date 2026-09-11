import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wovzo_mobile/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:wovzo_mobile/features/catalog/data/models/brand_model.dart';
import 'package:wovzo_mobile/features/merchant_products/presentation/bloc/merchant_brand_form_cubit.dart';

class MockCatalogRepository extends Mock implements CatalogRepository {}

void main() {
  late MerchantBrandFormCubit cubit;
  late MockCatalogRepository mockRepository;

  setUp(() {
    mockRepository = MockCatalogRepository();
    cubit = MerchantBrandFormCubit(repository: mockRepository);
  });

  tearDown(() {
    cubit.close();
  });

  const tBrand = BrandModel(
    id: '1',
    name: 'Test Brand',
    slug: 'test-brand',
    isActive: true,
  );

  group('createBrand', () {
    test('emits [loading, success] when creation is successful', () async {
      when(() => mockRepository.createBrand(any())).thenAnswer((_) async => tBrand);

      final expectedStates = [
        const MerchantBrandFormState(status: MerchantBrandFormStatus.loading),
        const MerchantBrandFormState(status: MerchantBrandFormStatus.success, brand: tBrand),
      ];

      expectLater(cubit.stream, emitsInOrder(expectedStates));

      await cubit.createBrand({'name': 'Test Brand'});
      verify(() => mockRepository.createBrand({'name': 'Test Brand'})).called(1);
    });

    test('emits [loading, error] when creation fails', () async {
      when(() => mockRepository.createBrand(any())).thenThrow(Exception('Failed'));

      final expectedStates = [
        const MerchantBrandFormState(status: MerchantBrandFormStatus.loading),
        const MerchantBrandFormState(status: MerchantBrandFormStatus.error, errorMessage: 'Failed'),
      ];

      expectLater(cubit.stream, emitsInOrder(expectedStates));

      await cubit.createBrand({'name': 'Test Brand'});
    });
  });
}
