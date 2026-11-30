import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wovzo_mobile/core/network/api_exception.dart';
import 'package:wovzo_mobile/features/merchant_reviews/data/datasources/merchant_reviews_remote_datasource.dart';
import 'package:wovzo_mobile/features/merchant_reviews/data/models/review_model.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late MerchantReviewsRemoteDataSourceImpl dataSource;

  setUp(() {
    mockDio = MockDio();
    dataSource = MerchantReviewsRemoteDataSourceImpl(dio: mockDio);
  });

  group('ReviewModel & PagedReviewResult', () {
    test('parses ReviewModel and PagedReviewResult from JSON', () {
      final paged = PagedReviewResult.fromJson(const {
        'data': [
          {
            'id': 'rev-1',
            'productId': 'prod-1',
            'customerId': 'cust-1',
            'customerDisplayName': 'Asha K.',
            'rating': 5,
            'title': 'Great quality',
            'reviewText': 'Loved the fabric.',
            'status': 0,
            'isVerifiedPurchase': true,
            'helpfulVotes': 3,
            'reportCount': 0,
            'createdAtUtc': '2026-11-01T10:00:00Z',
            'images': [
              {'id': 'img-1', 'imageUrl': 'https://img.test/1.jpg', 'displayOrder': 1}
            ],
          }
        ],
        'page': 1,
        'pageSize': 15,
        'totalCount': 1,
        'totalPages': 1,
        'hasPreviousPage': false,
        'hasNextPage': false,
      });

      expect(paged.data, hasLength(1));
      final r = paged.data.first;
      expect(r.id, 'rev-1');
      expect(r.customerDisplayName, 'Asha K.');
      expect(r.rating, 5);
      expect(r.status, ReviewStatus.pending);
      expect(r.isVerifiedPurchase, true);
      expect(r.images, hasLength(1));
    });

    test('parses ReviewStatisticsModel from JSON', () {
      final stats = ReviewStatisticsModel.fromJson(const {
        'averageRating': 4.5,
        'reviewCount': 10,
        'fiveStarCount': 6,
        'fourStarCount': 3,
        'threeStarCount': 1,
        'twoStarCount': 0,
        'oneStarCount': 0,
        'verifiedPurchaseCount': 8,
        'approvedCount': 10,
        'pendingCount': 2,
        'rejectedCount': 1,
        'hiddenCount': 0,
      });

      expect(stats.averageRating, 4.5);
      expect(stats.reviewCount, 10);
      expect(stats.pendingCount, 2);
    });
  });

  group('MerchantReviewsRemoteDataSourceImpl', () {
    test('getPendingReviews calls /api/v1/reviews/pending with pagination', () async {
      when(() => mockDio.get<Map<String, dynamic>>(
            '/api/v1/reviews/pending',
            queryParameters: {'page': 2, 'pageSize': 15},
          )).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/api/v1/reviews/pending'),
          data: const {'data': [], 'page': 2, 'pageSize': 15, 'totalCount': 0},
          statusCode: 200,
        ),
      );

      final result = await dataSource.getPendingReviews(page: 2, pageSize: 15);
      expect(result.page, 2);
      verify(() => mockDio.get<Map<String, dynamic>>(
            '/api/v1/reviews/pending',
            queryParameters: {'page': 2, 'pageSize': 15},
          )).called(1);
    });

    test('getProductReviews passes status and rating query params', () async {
      when(() => mockDio.get<Map<String, dynamic>>(
            '/api/v1/reviews/product/p1',
            queryParameters: {
              'page': 1,
              'pageSize': 15,
              'status': 1,
              'rating': 5,
            },
          )).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/api/v1/reviews/product/p1'),
          data: const {'data': [], 'page': 1, 'pageSize': 15, 'totalCount': 0},
          statusCode: 200,
        ),
      );

      await dataSource.getProductReviews(
        productId: 'p1',
        status: ReviewStatus.approved,
        rating: 5,
      );

      verify(() => mockDio.get<Map<String, dynamic>>(
            '/api/v1/reviews/product/p1',
            queryParameters: {
              'page': 1,
              'pageSize': 15,
              'status': 1,
              'rating': 5,
            },
          )).called(1);
    });

    test('approveReview and rejectReview call expected endpoints and payloads', () async {
      when(() => mockDio.post<Map<String, dynamic>>(
            '/api/v1/reviews/r1/approve',
          )).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/api/v1/reviews/r1/approve'),
          data: const {
            'id': 'r1',
            'productId': 'p1',
            'customerId': 'c1',
            'rating': 5,
            'title': 'Ok',
            'reviewText': 'Nice',
            'status': 1,
            'createdAtUtc': '2026-11-01T10:00:00Z',
          },
          statusCode: 200,
        ),
      );

      when(() => mockDio.post<Map<String, dynamic>>(
            '/api/v1/reviews/r1/reject',
            data: {'moderationNotes': 'Spam'},
          )).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/api/v1/reviews/r1/reject'),
          data: const {
            'id': 'r1',
            'productId': 'p1',
            'customerId': 'c1',
            'rating': 1,
            'title': 'Bad',
            'reviewText': 'Spam link',
            'status': 2,
            'createdAtUtc': '2026-11-01T10:00:00Z',
          },
          statusCode: 200,
        ),
      );

      final approved = await dataSource.approveReview('r1');
      expect(approved.status, ReviewStatus.approved);

      final rejected = await dataSource.rejectReview('r1', '  Spam  ');
      expect(rejected.status, ReviewStatus.rejected);
    });

    test('maps 403 DioException to ApiForbiddenException', () async {
      when(() => mockDio.get<Map<String, dynamic>>(
            '/api/v1/reviews/pending',
            queryParameters: any(named: 'queryParameters'),
          )).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/reviews/pending'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/api/v1/reviews/pending'),
            statusCode: 403,
            data: const {'detail': 'Forbidden'},
          ),
        ),
      );

      expect(
        () => dataSource.getPendingReviews(),
        throwsA(isA<ApiForbiddenException>()),
      );
    });
  });
}
