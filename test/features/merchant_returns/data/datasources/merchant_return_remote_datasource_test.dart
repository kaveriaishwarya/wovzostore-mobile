import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dio/dio.dart';
import 'package:wovzo_mobile/features/merchant_returns/data/datasources/merchant_return_remote_datasource.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late MerchantReturnRemoteDataSourceImpl dataSource;

  setUp(() {
    mockDio = MockDio();
    dataSource = MerchantReturnRemoteDataSourceImpl(dio: mockDio);
  });

  group('MerchantReturnRemoteDataSource', () {
    test('getReturns calls /api/v1/returns', () async {
      when(() => mockDio.get('/api/v1/returns')).thenAnswer(
        (_) async => Response(
          data: [],
          statusCode: 200,
          requestOptions: RequestOptions(path: '/api/v1/returns'),
        ),
      );

      final result = await dataSource.getReturns();
      expect(result, isA<List<dynamic>>());
      verify(() => mockDio.get('/api/v1/returns')).called(1);
    });

    test('initiateRefund calls /api/v1/returns/{id}/refund/initiate with amount', () async {
      when(() => mockDio.post(
        '/api/v1/returns/req-1/refund/initiate',
        data: any(named: 'data'),
      )).thenAnswer(
        (_) async => Response(
          statusCode: 200,
          requestOptions: RequestOptions(path: '/api/v1/returns/req-1/refund/initiate'),
        ),
      );

      await dataSource.initiateRefund('req-1', 50.5, 1);
      
      verify(() => mockDio.post(
        '/api/v1/returns/req-1/refund/initiate',
        data: {'amount': 50.5, 'method': 1},
      )).called(1);
    });
  });
}
