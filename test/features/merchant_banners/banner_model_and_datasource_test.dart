import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wovzo_mobile/core/network/api_exception.dart';
import 'package:wovzo_mobile/features/merchant_banners/data/datasources/merchant_banners_remote_datasource.dart';
import 'package:wovzo_mobile/features/merchant_banners/data/models/merchant_banner_model.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late MerchantBannersRemoteDataSourceImpl dataSource;

  setUp(() {
    mockDio = MockDio();
    dataSource = MerchantBannersRemoteDataSourceImpl(dio: mockDio);
  });

  group('MerchantBannerModel & Image Validation', () {
    test('parses BannerDto JSON correctly', () {
      final model = MerchantBannerModel.fromJson(const {
        'id': 'b1',
        'title': 'Summer Sale',
        'imageUrl': 'https://cdn.wovzo.test/summer.jpg',
        'linkType': 3,
        'linkValue': 'https://wovzo.test/sale',
        'sortOrder': 2,
        'isActive': true,
        'validFrom': '2026-06-01T00:00:00Z',
        'validUntil': '2026-06-30T23:59:59Z',
      });

      expect(model.id, 'b1');
      expect(model.title, 'Summer Sale');
      expect(model.linkType, BannerLinkType.externalUrl);
      expect(model.linkValue, 'https://wovzo.test/sale');
      expect(model.sortOrder, 2);
      expect(model.isActive, isTrue);
    });

    test('validateImageFile enforces format and 5MB size limit', () {
      expect(
        MerchantBannersRemoteDataSourceImpl.validateImageFile('banner.gif', 1024),
        contains('Unsupported image format'),
      );
      expect(
        MerchantBannersRemoteDataSourceImpl.validateImageFile('banner.png', 0),
        contains('empty'),
      );
      expect(
        MerchantBannersRemoteDataSourceImpl.validateImageFile(
          'banner.jpg',
          6 * 1024 * 1024,
        ),
        contains('5 MB'),
      );
      expect(
        MerchantBannersRemoteDataSourceImpl.validateImageFile('banner.webp', 1024),
        isNull,
      );
    });
  });

  group('MerchantBannersRemoteDataSourceImpl', () {
    test('getBanners calls /api/v1/catalog/banners with includeInactive', () async {
      when(() => mockDio.get<List<dynamic>>(
            '/api/v1/catalog/banners',
            queryParameters: {'includeInactive': true},
          )).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/api/v1/catalog/banners'),
          data: const [
            {
              'id': 'b1',
              'title': 'Hero',
              'imageUrl': 'https://img.test/1.png',
              'linkType': 0,
              'sortOrder': 1,
              'isActive': true,
            }
          ],
          statusCode: 200,
        ),
      );

      final result = await dataSource.getBanners();
      expect(result, hasLength(1));
      expect(result.first.title, 'Hero');
    });

    test('uploadBannerImage posts multipart FormData to upload-image', () async {
      final tempFile = File('${Directory.systemTemp.path}/test_banner.png');
      await tempFile.writeAsBytes([1, 2, 3, 4]);
      addTearDown(() async {
        if (await tempFile.exists()) await tempFile.delete();
      });

      when(() => mockDio.post<Map<String, dynamic>>(
            '/api/v1/catalog/banners/upload-image',
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer(
        (_) async => Response(
          requestOptions:
              RequestOptions(path: '/api/v1/catalog/banners/upload-image'),
          data: const {'imageUrl': 'https://localhost:5162/uploads/banners/1.png'},
          statusCode: 200,
        ),
      );

      final url = await dataSource.uploadBannerImage(tempFile.path);
      expect(url, 'https://localhost:5162/uploads/banners/1.png');
      verify(() => mockDio.post<Map<String, dynamic>>(
            '/api/v1/catalog/banners/upload-image',
            data: any(named: 'data', that: isA<FormData>()),
            options: any(named: 'options'),
          )).called(1);
    });

    test('activate, deactivate, and delete call expected endpoints', () async {
      when(() => mockDio.post<void>(any())).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: 200,
        ),
      );
      when(() => mockDio.delete<void>(any())).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: 204,
        ),
      );

      await dataSource.activateBanner('b1');
      await dataSource.deactivateBanner('b1');
      await dataSource.deleteBanner('b1');

      verify(() => mockDio.post<void>('/api/v1/catalog/banners/b1/activate'))
          .called(1);
      verify(() => mockDio.post<void>('/api/v1/catalog/banners/b1/deactivate'))
          .called(1);
      verify(() => mockDio.delete<void>('/api/v1/catalog/banners/b1'))
          .called(1);
    });

    test('maps 403 DioException to ApiForbiddenException', () async {
      when(() => mockDio.delete<void>('/api/v1/catalog/banners/b1')).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/catalog/banners/b1'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/api/v1/catalog/banners/b1'),
            statusCode: 403,
            data: const {'detail': 'Forbidden'},
          ),
        ),
      );

      expect(
        () => dataSource.deleteBanner('b1'),
        throwsA(isA<ApiForbiddenException>()),
      );
    });
  });
}
