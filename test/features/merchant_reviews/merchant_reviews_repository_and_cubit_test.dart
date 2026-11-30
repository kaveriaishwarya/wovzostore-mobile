import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wovzo_mobile/core/network/api_exception.dart';
import 'package:wovzo_mobile/features/merchant_reviews/data/datasources/merchant_reviews_remote_datasource.dart';
import 'package:wovzo_mobile/features/merchant_reviews/data/models/review_model.dart';
import 'package:wovzo_mobile/features/merchant_reviews/data/repositories/merchant_reviews_repository_impl.dart';
import 'package:wovzo_mobile/features/merchant_reviews/domain/repositories/merchant_reviews_repository.dart';
import 'package:wovzo_mobile/features/merchant_reviews/presentation/bloc/merchant_review_detail_cubit.dart';
import 'package:wovzo_mobile/features/merchant_reviews/presentation/bloc/merchant_review_detail_state.dart';
import 'package:wovzo_mobile/features/merchant_reviews/presentation/bloc/merchant_reviews_cubit.dart';
import 'package:wovzo_mobile/features/merchant_reviews/presentation/bloc/merchant_reviews_state.dart';

class MockDataSource extends Mock implements MerchantReviewsRemoteDataSource {}

class MockRepository extends Mock implements MerchantReviewsRepository {}

ReviewModel _sampleReview({
  String id = 'r1',
  String productId = 'p1',
  String title = 'Awesome',
  int rating = 5,
  ReviewStatus status = ReviewStatus.pending,
}) {
  return ReviewModel(
    id: id,
    productId: productId,
    customerId: 'c1',
    customerDisplayName: 'Priya S.',
    rating: rating,
    title: title,
    reviewText: 'Very comfortable.',
    status: status,
    isVerifiedPurchase: true,
    createdAtUtc: DateTime.utc(2026, 11, 1),
  );
}

void main() {
  group('MerchantReviewsRepositoryImpl', () {
    late MockDataSource dataSource;
    late MerchantReviewsRepositoryImpl repo;

    setUp(() {
      dataSource = MockDataSource();
      repo = MerchantReviewsRepositoryImpl(remoteDataSource: dataSource);
    });

    test('delegates getPendingReviews and propagates ApiException', () async {
      when(() => dataSource.getPendingReviews(page: 1, pageSize: 15))
          .thenAnswer((_) async => PagedReviewResult(data: [_sampleReview()]));

      final res = await repo.getPendingReviews();
      expect(res.data, hasLength(1));

      when(() => dataSource.getReviewById('missing'))
          .thenThrow(const ApiNotFoundException(message: 'Not found'));
      expect(
        () => repo.getReviewById('missing'),
        throwsA(isA<ApiNotFoundException>()),
      );
    });
  });

  group('MerchantReviewsCubit', () {
    late MockRepository repository;
    late MerchantReviewsCubit cubit;

    setUp(() {
      repository = MockRepository();
      when(() => repository.getStoreProducts(pageSize: 50)).thenAnswer(
        (_) async => const [ReviewProductSummary(id: 'p1', name: 'Kurta')],
      );
      cubit = MerchantReviewsCubit(repository: repository);
    });

    tearDown(() => cubit.close());

    blocTest<MerchantReviewsCubit, MerchantReviewsState>(
      'emits loading then loaded for pending queue',
      build: () {
        when(() => repository.getPendingReviews(page: 1, pageSize: 15))
            .thenAnswer(
          (_) async => PagedReviewResult(
            data: [_sampleReview()],
            page: 1,
            pageSize: 15,
            totalCount: 1,
            hasNextPage: false,
          ),
        );
        return cubit;
      },
      act: (c) => c.loadReviews(),
      expect: () => [
        isA<MerchantReviewsState>()
            .having((s) => s.loadStatus, 'status', MerchantReviewsLoadStatus.loading),
        isA<MerchantReviewsState>()
            .having((s) => s.loadStatus, 'status', MerchantReviewsLoadStatus.loaded)
            .having((s) => s.reviews.length, 'count', 1),
      ],
    );

    test('supports pagination via loadMore', () async {
      when(() => repository.getPendingReviews(page: 1, pageSize: 15))
          .thenAnswer(
        (_) async => PagedReviewResult(
          data: [_sampleReview(id: 'r1')],
          page: 1,
          pageSize: 15,
          totalCount: 2,
          hasNextPage: true,
        ),
      );
      when(() => repository.getPendingReviews(page: 2, pageSize: 15))
          .thenAnswer(
        (_) async => PagedReviewResult(
          data: [_sampleReview(id: 'r2')],
          page: 2,
          pageSize: 15,
          totalCount: 2,
          hasNextPage: false,
        ),
      );

      await cubit.loadReviews();
      expect(cubit.state.reviews.map((e) => e.id), ['r1']);
      expect(cubit.state.hasNextPage, isTrue);

      await cubit.loadMore();
      expect(cubit.state.reviews.map((e) => e.id), ['r1', 'r2']);
      expect(cubit.state.hasNextPage, isFalse);
    });

    test('syncContext clears cached state on store switch and logout', () async {
      when(() => repository.getPendingReviews(page: 1, pageSize: 15))
          .thenAnswer(
        (_) async => PagedReviewResult(data: [_sampleReview()]),
      );

      await cubit.syncContext(userId: 'u1', storeId: 'store-A');
      await cubit.loadReviews();
      expect(cubit.state.reviews, hasLength(1));

      when(() => repository.getPendingReviews(page: 1, pageSize: 15))
          .thenAnswer((_) async => const PagedReviewResult(data: []));
      await cubit.syncContext(userId: 'u1', storeId: 'store-B');
      expect(cubit.state.activeStoreId, 'store-B');
      expect(cubit.state.reviews, isEmpty);

      await cubit.syncContext(userId: null, storeId: null);
      expect(cubit.state.loadStatus, MerchantReviewsLoadStatus.initial);
      expect(cubit.state.activeStoreId, isNull);
    });
  });

  group('MerchantReviewDetailCubit', () {
    late MockRepository repository;
    late MerchantReviewDetailCubit cubit;

    setUp(() {
      repository = MockRepository();
      cubit = MerchantReviewDetailCubit(repository: repository);
    });

    tearDown(() => cubit.close());

    test('rejectReview validates non-empty notes', () async {
      final ok = await cubit.rejectReview('r1', '   ');
      expect(ok, isFalse);
      expect(cubit.state.errorMessage, contains('rejection notes'));
      verifyNever(() => repository.rejectReview(any(), any()));
    });

    test('prevents duplicate approve submission while submitting', () async {
      when(() => repository.approveReview('r1')).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return _sampleReview(status: ReviewStatus.approved);
      });

      final f1 = cubit.approveReview('r1');
      final f2 = cubit.approveReview('r1');

      final results = await Future.wait([f1, f2]);
      expect(results[0], isTrue);
      expect(results[1], isFalse);
      verify(() => repository.approveReview('r1')).called(1);
      expect(cubit.state.status, MerchantReviewDetailStatus.loaded);
      expect(cubit.state.review?.status, ReviewStatus.approved);
    });
  });
}
