import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wovzo_mobile/core/network/api_exception.dart';
import 'package:wovzo_mobile/features/merchant_banners/data/datasources/merchant_banners_remote_datasource.dart';
import 'package:wovzo_mobile/features/merchant_banners/data/models/merchant_banner_model.dart';
import 'package:wovzo_mobile/features/merchant_banners/data/repositories/merchant_banners_repository_impl.dart';
import 'package:wovzo_mobile/features/merchant_banners/domain/repositories/merchant_banners_repository.dart';
import 'package:wovzo_mobile/features/merchant_banners/presentation/bloc/merchant_banner_detail_cubit.dart';
import 'package:wovzo_mobile/features/merchant_banners/presentation/bloc/merchant_banners_cubit.dart';
import 'package:wovzo_mobile/features/merchant_banners/presentation/bloc/merchant_banners_state.dart';

class MockDataSource extends Mock implements MerchantBannersRemoteDataSource {}

class MockRepository extends Mock implements MerchantBannersRepository {}

MerchantBannerModel _sampleBanner({
  String id = 'b1',
  String title = 'Summer Sale',
  int sortOrder = 1,
  bool isActive = true,
  BannerLinkType linkType = BannerLinkType.none,
}) {
  return MerchantBannerModel(
    id: id,
    title: title,
    imageUrl: 'https://cdn.wovzo.test/$id.jpg',
    linkType: linkType,
    sortOrder: sortOrder,
    isActive: isActive,
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const CreateBannerRequest(title: 'T', imageUrl: 'https://x.test/a.jpg'),
    );
    registerFallbackValue(
      const UpdateBannerRequest(
        id: 'b1',
        title: 'T',
        imageUrl: 'https://x.test/a.jpg',
      ),
    );
  });

  group('MerchantBannersRepositoryImpl', () {
    late MockDataSource dataSource;
    late MerchantBannersRepositoryImpl repo;

    setUp(() {
      dataSource = MockDataSource();
      repo = MerchantBannersRepositoryImpl(remoteDataSource: dataSource);
    });

    test('delegates getBanners and propagates ApiException', () async {
      when(() => dataSource.getBanners(includeInactive: true))
          .thenAnswer((_) async => [_sampleBanner()]);

      final list = await repo.getBanners();
      expect(list, hasLength(1));

      when(() => dataSource.getBannerById('missing'))
          .thenThrow(const ApiNotFoundException(message: 'Not found'));
      expect(
        () => repo.getBannerById('missing'),
        throwsA(isA<ApiNotFoundException>()),
      );
    });
  });

  group('MerchantBannersCubit', () {
    late MockRepository repository;
    late MerchantBannersCubit cubit;

    setUp(() {
      repository = MockRepository();
      cubit = MerchantBannersCubit(repository: repository);
    });

    tearDown(() => cubit.close());

    blocTest<MerchantBannersCubit, MerchantBannersState>(
      'emits loading then loaded on loadBanners',
      build: () {
        when(() => repository.getBanners(includeInactive: true))
            .thenAnswer((_) async => [_sampleBanner()]);
        return cubit;
      },
      act: (c) => c.loadBanners(),
      expect: () => [
        isA<MerchantBannersState>()
            .having((s) => s.loadStatus, 'status', MerchantBannersLoadStatus.loading),
        isA<MerchantBannersState>()
            .having((s) => s.loadStatus, 'status', MerchantBannersLoadStatus.loaded)
            .having((s) => s.banners.length, 'count', 1),
      ],
    );

    test('filters by search, status, linkType and sorts by sortOrder', () async {
      when(() => repository.getBanners(includeInactive: true)).thenAnswer(
        (_) async => [
          _sampleBanner(id: '2', title: 'Beta', sortOrder: 5, isActive: false),
          _sampleBanner(
            id: '1',
            title: 'Alpha',
            sortOrder: 1,
            isActive: true,
            linkType: BannerLinkType.externalUrl,
          ),
        ],
      );

      await cubit.loadBanners();
      expect(cubit.state.filteredBanners.map((e) => e.id), ['1', '2']);

      cubit.setStatusFilter(false);
      expect(cubit.state.filteredBanners.map((e) => e.id), ['2']);

      cubit.setStatusFilter(null);
      cubit.setLinkTypeFilter(BannerLinkType.externalUrl);
      expect(cubit.state.filteredBanners.map((e) => e.id), ['1']);

      cubit.setLinkTypeFilter(null);
      cubit.setSearchQuery('beta');
      expect(cubit.state.filteredBanners.map((e) => e.id), ['2']);
    });

    test('syncContext clears cached state on store switch and logout', () async {
      when(() => repository.getBanners(includeInactive: true))
          .thenAnswer((_) async => [_sampleBanner()]);

      await cubit.syncContext(userId: 'u1', storeId: 'store-A');
      await cubit.loadBanners();
      expect(cubit.state.banners, hasLength(1));

      when(() => repository.getBanners(includeInactive: true))
          .thenAnswer((_) async => []);
      await cubit.syncContext(userId: 'u1', storeId: 'store-B');
      expect(cubit.state.activeStoreId, 'store-B');
      expect(cubit.state.banners, isEmpty);

      await cubit.syncContext(userId: null, storeId: null);
      expect(cubit.state.loadStatus, MerchantBannersLoadStatus.initial);
      expect(cubit.state.activeStoreId, isNull);
    });
  });

  group('MerchantBannerDetailCubit', () {
    late MockRepository repository;
    late MerchantBannerDetailCubit cubit;

    setUp(() {
      repository = MockRepository();
      cubit = MerchantBannerDetailCubit(repository: repository);
    });

    tearDown(() => cubit.close());

    test('createBanner uploads local image before creating banner', () async {
      when(() => repository.uploadBannerImage('/tmp/hero.png', fileName: 'hero.png'))
          .thenAnswer((_) async => 'https://cdn.wovzo.test/hero.png');
      when(() => repository.createBanner(any()))
          .thenAnswer((_) async => _sampleBanner());

      final created = await cubit.createBanner(
        const CreateBannerRequest(title: 'Hero', imageUrl: ''),
        localImagePath: '/tmp/hero.png',
        localImageName: 'hero.png',
        localImageBytes: 2048,
      );

      expect(created, isNotNull);
      verify(() => repository.uploadBannerImage('/tmp/hero.png', fileName: 'hero.png'))
          .called(1);
      verify(() => repository.createBanner(any())).called(1);
    });

    test('updateBanner preserves existing imageUrl when no local image is picked',
        () async {
      when(() => repository.updateBanner('b1', any()))
          .thenAnswer((_) async => _sampleBanner(title: 'Updated'));

      final updated = await cubit.updateBanner(
        'b1',
        const UpdateBannerRequest(
          id: 'b1',
          title: 'Updated',
          imageUrl: 'https://cdn.wovzo.test/b1.jpg',
        ),
      );

      expect(updated?.title, 'Updated');
      verifyNever(() => repository.uploadBannerImage(any(), fileName: any(named: 'fileName')));
    });

    test('prevents duplicate submission while submitting', () async {
      when(() => repository.activateBanner('b1')).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      when(() => repository.getBannerById('b1'))
          .thenAnswer((_) async => _sampleBanner(isActive: true));

      final f1 = cubit.activateBanner('b1');
      final f2 = cubit.activateBanner('b1');

      final results = await Future.wait([f1, f2]);
      expect(results[0], isTrue);
      expect(results[1], isFalse);
      verify(() => repository.activateBanner('b1')).called(1);
    });
  });
}
