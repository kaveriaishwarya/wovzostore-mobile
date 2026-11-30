import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wovzo_mobile/core/network/api_exception.dart';
import 'package:wovzo_mobile/features/merchant_promotions/data/datasources/merchant_promotions_remote_datasource.dart';
import 'package:wovzo_mobile/features/merchant_promotions/data/models/promotion_model.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late MerchantPromotionsRemoteDataSourceImpl dataSource;

  setUp(() {
    mockDio = MockDio();
    dataSource = MerchantPromotionsRemoteDataSourceImpl(dio: mockDio);
  });

  group('PromotionModel', () {
    test('parses complete JSON correctly', () {
      final model = PromotionModel.fromJson(const {
        'id': 'promo-1',
        'promotionCode': 'SAVE20',
        'name': 'Save 20%',
        'description': 'Winter discount',
        'promotionType': 1,
        'promotionTypeName': 'CouponCode',
        'discountType': 1,
        'discountTypeName': 'Percentage',
        'discountValue': 20,
        'maximumDiscountAmount': 500,
        'minimumOrderAmount': 1000,
        'usageLimit': 100,
        'usageCount': 12,
        'priority': 5,
        'stackable': true,
        'status': 2,
        'statusName': 'Active',
        'startsAtUtc': '2026-01-01T00:00:00Z',
        'endsAtUtc': '2026-12-31T23:59:59Z',
        'applicableProducts': ['p1'],
        'applicableCategories': ['c1'],
        'applicableCustomerGroups': ['VIP'],
      });

      expect(model.id, 'promo-1');
      expect(model.promotionCode, 'SAVE20');
      expect(model.promotionType, PromotionType.couponCode);
      expect(model.discountType, DiscountType.percentage);
      expect(model.discountValue, 20.0);
      expect(model.maximumDiscountAmount, 500.0);
      expect(model.minimumOrderAmount, 1000.0);
      expect(model.usageLimit, 100);
      expect(model.usageCount, 12);
      expect(model.stackable, true);
      expect(model.status, PromotionStatus.active);
      expect(model.formattedDiscount, '20%');
      expect(model.isCoupon, true);
    });

    test('handles missing optional fields safely', () {
      final model = PromotionModel.fromJson(const {
        'id': 'promo-2',
        'promotionCode': 'FLAT50',
        'name': 'Flat 50',
        'promotionType': 2,
        'discountType': 2,
        'discountValue': 50,
        'status': 1,
      });

      expect(model.description, isNull);
      expect(model.maximumDiscountAmount, isNull);
      expect(model.usageLimit, isNull);
      expect(model.startsAtUtc, isNull);
      expect(model.endsAtUtc, isNull);
      expect(model.minimumOrderAmount, 0.0);
      expect(model.usageCount, 0);
      expect(model.formattedDiscount, '\u20B950');
      expect(model.isCoupon, false);
    });

    test('CreatePromotionRequest normalizes code and zeroes FreeShipping value', () {
      const req = CreatePromotionRequest(
        promotionCode: '  freeship  ',
        name: '  Free Delivery ',
        promotionType: PromotionType.automatic,
        discountType: DiscountType.freeShipping,
        discountValue: 99,
      );

      final json = req.toJson();
      expect(json['promotionCode'], 'FREESHIP');
      expect(json['name'], 'Free Delivery');
      expect(json['discountValue'], 0);
    });
  });

  group('MerchantPromotionsRemoteDataSourceImpl', () {
    test('getApplicablePromotions calls /api/v1/promotions/applicable', () async {
      when(() => mockDio.get<List<dynamic>>('/api/v1/promotions/applicable'))
          .thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/api/v1/promotions/applicable'),
          data: [
            {
              'id': '1',
              'promotionCode': 'CODE1',
              'name': 'Promo 1',
              'promotionType': 1,
              'discountType': 1,
              'discountValue': 10,
              'status': 2,
            }
          ],
          statusCode: 200,
        ),
      );

      final result = await dataSource.getApplicablePromotions();
      expect(result, hasLength(1));
      expect(result.first.promotionCode, 'CODE1');
      verify(() => mockDio.get<List<dynamic>>('/api/v1/promotions/applicable'))
          .called(1);
    });

    test('getPromotionByCode normalizes code in URL', () async {
      when(() => mockDio.get<Map<String, dynamic>>(
              '/api/v1/promotions/code/WINTER50'))
          .thenAnswer(
        (_) async => Response(
          requestOptions:
              RequestOptions(path: '/api/v1/promotions/code/WINTER50'),
          data: {
            'id': '2',
            'promotionCode': 'WINTER50',
            'name': 'Winter',
            'promotionType': 1,
            'discountType': 1,
            'discountValue': 50,
            'status': 1,
          },
          statusCode: 200,
        ),
      );

      final result = await dataSource.getPromotionByCode(' winter50 ');
      expect(result.id, '2');
      expect(result.status, PromotionStatus.draft);
    });

    test('createPromotion posts payload and strips quotes from id', () async {
      const req = CreatePromotionRequest(
        promotionCode: 'NEW10',
        name: 'New 10',
        promotionType: PromotionType.couponCode,
        discountType: DiscountType.percentage,
        discountValue: 10,
      );

      when(() => mockDio.post<dynamic>('/api/v1/promotions',
              data: any(named: 'data')))
          .thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/api/v1/promotions'),
          data: '"abc-123"',
          statusCode: 201,
        ),
      );

      final id = await dataSource.createPromotion(req);
      expect(id, 'abc-123');
    });

    test('activate/deactivate/expire call expected endpoints', () async {
      when(() => mockDio.post<void>(any())).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: 200,
        ),
      );

      await dataSource.activatePromotion('p1');
      await dataSource.deactivatePromotion('p1');
      await dataSource.expirePromotion('p1');

      verify(() => mockDio.post<void>('/api/v1/promotions/p1/activate'))
          .called(1);
      verify(() => mockDio.post<void>('/api/v1/promotions/p1/deactivate'))
          .called(1);
      verify(() => mockDio.post<void>('/api/v1/promotions/p1/expire'))
          .called(1);
    });

    test('maps 409 DioException to ApiUnknownException with statusCode 409', () async {
      when(() => mockDio.post<dynamic>('/api/v1/promotions',
              data: any(named: 'data')))
          .thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/promotions'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/api/v1/promotions'),
            statusCode: 409,
            data: {'detail': 'Duplicate code'},
          ),
        ),
      );

      const req = CreatePromotionRequest(
        promotionCode: 'DUP',
        name: 'Dup',
        promotionType: PromotionType.couponCode,
        discountType: DiscountType.flat,
        discountValue: 10,
      );

      expect(
        () => dataSource.createPromotion(req),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 409)),
      );
    });
  });
}
