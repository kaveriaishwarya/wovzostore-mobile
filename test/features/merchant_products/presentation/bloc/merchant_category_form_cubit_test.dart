import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wovzo_mobile/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:wovzo_mobile/features/catalog/data/models/category_model.dart';
import 'package:wovzo_mobile/features/merchant_products/presentation/bloc/merchant_category_form_cubit.dart';

class MockCatalogRepository extends Mock implements CatalogRepository {}

void main() {
  late MerchantCategoryFormCubit cubit;
  late MockCatalogRepository mockRepository;

  setUp(() {
    mockRepository = MockCatalogRepository();
    cubit = MerchantCategoryFormCubit(repository: mockRepository);
  });

  tearDown(() {
    cubit.close();
  });

  const tCategory = CategoryModel(
    id: '1',
    name: 'Test Category',
    slug: 'test-category',
    sortOrder: 0,
    isActive: true,
  );

  group('createCategory', () {
    test('emits [loading, success] when creation is successful', () async {
      when(() => mockRepository.createCategory(any())).thenAnswer((_) async => tCategory);

      final expectedStates = [
        const MerchantCategoryFormState(status: MerchantCategoryFormStatus.loading),
        const MerchantCategoryFormState(status: MerchantCategoryFormStatus.success, category: tCategory),
      ];

      expectLater(cubit.stream, emitsInOrder(expectedStates));

      await cubit.createCategory({'name': 'Test Category'});
      verify(() => mockRepository.createCategory({'name': 'Test Category'})).called(1);
    });

    test('emits [loading, error] when creation fails', () async {
      when(() => mockRepository.createCategory(any())).thenThrow(Exception('Failed'));

      final expectedStates = [
        const MerchantCategoryFormState(status: MerchantCategoryFormStatus.loading),
        const MerchantCategoryFormState(status: MerchantCategoryFormStatus.error, errorMessage: 'Failed'),
      ];

      expectLater(cubit.stream, emitsInOrder(expectedStates));

      await cubit.createCategory({'name': 'Test Category'});
    });
  });
}
