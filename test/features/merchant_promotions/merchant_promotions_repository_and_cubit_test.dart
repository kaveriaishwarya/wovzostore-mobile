import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wovzo_mobile/core/network/api_exception.dart';
import 'package:wovzo_mobile/features/merchant_promotions/data/datasources/merchant_promotions_remote_datasource.dart';
import 'package:wovzo_mobile/features/merchant_promotions/data/models/promotion_model.dart';
import 'package:wovzo_mobile/features/merchant_promotions/data/repositories/merchant_promotions_repository_impl.dart';
import 'package:wovzo_mobile/features/merchant_promotions/domain/repositories/merchant_promotions_repository.dart';
import 'package:wovzo_mobile/features/merchant_promotions/presentation/bloc/merchant_promotion_detail_cubit.dart';
import 'package:wovzo_mobile/features/merchant_promotions/presentation/bloc/merchant_promotion_detail_state.dart';
import 'package:wovzo_mobile/features/merchant_promotions/presentation/bloc/merchant_promotions_cubit.dart';
import 'package:wovzo_mobile/features/merchant_promotions/presentation/bloc/merchant_promotions_state.dart';

class MockDataSource extends Mock
    implements MerchantPromotionsRemoteDataSource {}

class MockRepository extends Mock implements MerchantPromotionsRepository {}

PromotionModel _samplePromo({
  String id = 'p1',
  String code = 'SAVE10',
  String name = 'Save 10%',
  PromotionType type = PromotionType.couponCode,
  DiscountType discountType = DiscountType.percentage,
  PromotionStatus status = PromotionStatus.active,
}) {
  return PromotionModel(
    id: id,
    promotionCode: code,
    name: name,
    promotionType: type,
    promotionTypeName: type.label,
    discountType: discountType,
    discountTypeName: discountType.label,
    discountValue: 10,
    status: status,
    statusName: status.label,
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const CreatePromotionRequest(
        promotionCode: 'FALLBACK',
        name: 'Fallback',
        promotionType: PromotionType.couponCode,
        discountType: DiscountType.percentage,
        discountValue: 10,
      ),
    );
    registerFallbackValue(
      const UpdatePromotionRequest(name: 'Fallback'),
    );
  });

  group('MerchantPromotionsRepositoryImpl', () {
    late MockDataSource dataSource;
    late MerchantPromotionsRepositoryImpl repo;

    setUp(() {
      dataSource = MockDataSource();
      repo = MerchantPromotionsRepositoryImpl(remoteDataSource: dataSource);
    });

    test('delegates getPromotions to getApplicablePromotions', () async {
      final list = [_samplePromo()];
      when(() => dataSource.getApplicablePromotions())
          .thenAnswer((_) async => list);

      final result = await repo.getPromotions();
      expect(result, list);
      verify(() => dataSource.getApplicablePromotions()).called(1);
    });

    test('propagates ApiException on error', () async {
      when(() => dataSource.getPromotionById('bad'))
          .thenThrow(const ApiNotFoundException(message: 'Not found'));

      expect(
        () => repo.getPromotionById('bad'),
        throwsA(isA<ApiNotFoundException>()),
      );
    });
  });

  group('MerchantPromotionsCubit', () {
    late MockRepository repository;
    late MerchantPromotionsCubit cubit;

    setUp(() {
      repository = MockRepository();
      cubit = MerchantPromotionsCubit(repository: repository);
    });

    tearDown(() => cubit.close());

    blocTest<MerchantPromotionsCubit, MerchantPromotionsState>(
      'emits loading then loaded on loadPromotions success',
      build: () {
        when(() => repository.getPromotions())
            .thenAnswer((_) async => [_samplePromo()]);
        return cubit;
      },
      act: (c) => c.loadPromotions(),
      expect: () => [
        isA<MerchantPromotionsState>()
            .having((s) => s.status, 'status', MerchantPromotionsStatus.loading),
        isA<MerchantPromotionsState>()
            .having((s) => s.status, 'status', MerchantPromotionsStatus.loaded)
            .having((s) => s.promotions.length, 'count', 1),
      ],
    );

    test('filters by searchQuery, promotionType, and discountType', () async {
      final items = [
        _samplePromo(
          id: '1',
          code: 'COUPON10',
          name: 'Coupon Ten',
          type: PromotionType.couponCode,
          discountType: DiscountType.percentage,
        ),
        _samplePromo(
          id: '2',
          code: 'AUTOFLAT',
          name: 'Auto Flat',
          type: PromotionType.automatic,
          discountType: DiscountType.flat,
        ),
      ];
      when(() => repository.getPromotions()).thenAnswer((_) async => items);

      await cubit.loadPromotions();
      expect(cubit.state.filteredPromotions, hasLength(2));

      cubit.setPromotionTypeFilter(PromotionType.couponCode);
      expect(cubit.state.filteredPromotions.map((e) => e.id), ['1']);

      cubit.setPromotionTypeFilter(null);
      cubit.setDiscountTypeFilter(DiscountType.flat);
      expect(cubit.state.filteredPromotions.map((e) => e.id), ['2']);

      cubit.setDiscountTypeFilter(null);
      cubit.setSearchQuery('coupon');
      expect(cubit.state.filteredPromotions.map((e) => e.id), ['1']);
    });

    test('syncContext clears cached state when store changes and reloads if loaded',
        () async {
      when(() => repository.getPromotions())
          .thenAnswer((_) async => [_samplePromo()]);

      await cubit.syncContext(userId: 'u1', storeId: 'store-A');
      await cubit.loadPromotions();
      expect(cubit.state.promotions, hasLength(1));

      when(() => repository.getPromotions()).thenAnswer((_) async => []);
      await cubit.syncContext(userId: 'u1', storeId: 'store-B');
      expect(cubit.state.activeStoreId, 'store-B');
      expect(cubit.state.promotions, isEmpty);

      await cubit.syncContext(userId: null, storeId: null);
      expect(cubit.state.status, MerchantPromotionsStatus.initial);
      expect(cubit.state.activeStoreId, isNull);
    });

    test('lookupByCode sets lookupError on 404', () async {
      when(() => repository.getPromotionByCode('MISSING'))
          .thenThrow(const ApiNotFoundException(message: 'Not found'));

      final res = await cubit.lookupByCode('missing');
      expect(res, isNull);
      expect(cubit.state.lookupError, contains('MISSING'));
    });
  });

  group('MerchantPromotionDetailCubit', () {
    late MockRepository repository;
    late MerchantPromotionDetailCubit cubit;

    setUp(() {
      repository = MockRepository();
      cubit = MerchantPromotionDetailCubit(repository: repository);
    });

    tearDown(() => cubit.close());

    test('createPromotion with activateImmediately calls activatePromotion',
        () async {
      when(() => repository.createPromotion(any()))
          .thenAnswer((_) async => 'new-id');
      when(() => repository.activatePromotion('new-id'))
          .thenAnswer((_) async {});

      final id = await cubit.createPromotion(
        const CreatePromotionRequest(
          promotionCode: 'NEW20',
          name: 'New 20',
          promotionType: PromotionType.couponCode,
          discountType: DiscountType.percentage,
          discountValue: 20,
        ),
        activateImmediately: true,
      );

      expect(id, 'new-id');
      expect(cubit.state.status, MerchantPromotionDetailStatus.success);
      verify(() => repository.activatePromotion('new-id')).called(1);
    });

    test('createPromotion handles 409 duplicate code clearly', () async {
      when(() => repository.createPromotion(any())).thenThrow(
        const ApiUnknownException(message: 'Conflict', statusCode: 409),
      );

      final id = await cubit.createPromotion(
        const CreatePromotionRequest(
          promotionCode: 'DUP20',
          name: 'Dup 20',
          promotionType: PromotionType.couponCode,
          discountType: DiscountType.percentage,
          discountValue: 20,
        ),
      );

      expect(id, isNull);
      expect(cubit.state.status, MerchantPromotionDetailStatus.error);
      expect(cubit.state.errorMessage, contains('already exists'));
    });

    test('prevents duplicate submission while submitting', () async {
      when(() => repository.createPromotion(any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return 'id-1';
      });

      const req = CreatePromotionRequest(
        promotionCode: 'ONCE',
        name: 'Once',
        promotionType: PromotionType.automatic,
        discountType: DiscountType.flat,
        discountValue: 50,
      );

      final f1 = cubit.createPromotion(req);
      final f2 = cubit.createPromotion(req);

      final results = await Future.wait([f1, f2]);
      expect(results[0], 'id-1');
      expect(results[1], isNull);
      verify(() => repository.createPromotion(any())).called(1);
    });

    test('activatePromotion refreshes detail after success', () async {
      when(() => repository.activatePromotion('p1')).thenAnswer((_) async {});
      when(() => repository.getPromotionById('p1'))
          .thenAnswer((_) async => _samplePromo(status: PromotionStatus.active));

      final ok = await cubit.activatePromotion('p1');
      expect(ok, isTrue);
      expect(cubit.state.promotion?.status, PromotionStatus.active);
    });
  });
}
