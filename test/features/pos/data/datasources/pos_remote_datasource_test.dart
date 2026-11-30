import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wovzo_mobile/features/pos/data/datasources/pos_remote_datasource.dart';
import 'package:wovzo_mobile/features/pos/data/models/pos_cart_item_model.dart';
import 'package:wovzo_mobile/features/pos/data/models/pos_customer_model.dart';

class _MockHttpAdapter implements HttpClientAdapter {
  final ResponseBody Function(RequestOptions options) handler;
  _MockHttpAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async =>
      handler(options);

  @override
  void close({bool force = false}) {}
}

void main() {
  group('PosRemoteDataSourceImpl Tests', () {
    late Dio dio;
    late PosRemoteDataSourceImpl dataSource;

    setUp(() {
      dio = Dio(BaseOptions(baseUrl: 'http://localhost:5162'));
      dataSource = PosRemoteDataSourceImpl(dio: dio);
    });

    test('searchProducts parses /api/v1/catalog/products items response into PagedResult', () async {
      dio.httpClientAdapter = _MockHttpAdapter((options) {
        expect(options.method, 'GET');
        expect(options.path, '/api/v1/catalog/products');
        return ResponseBody.fromString(
          jsonEncode({
            'items': [
              {
                'id': 'prod-1',
                'name': 'Wovzo Headphones',
                'slug': 'wovzo-headphones',
                'categoryId': 'cat-1',
                'status': 1,
                'basePrice': 2499.0,
                'isActive': true,
                'isFeatured': true,
                'variants': [],
                'images': [],
              },
            ],
            'totalCount': 1,
            'page': 1,
            'pageSize': 20,
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final result = await dataSource.searchProducts('Headphones');
      expect(result.data.length, 1);
      expect(result.data.first.name, 'Wovzo Headphones');
    });

    test('processPosSale uses /api/v1/pos/carts, items, and checkout endpoints with CashOnDelivery (2)', () async {
      final calls = <String>[];
      dio.httpClientAdapter = _MockHttpAdapter((options) {
        calls.add('${options.method} ${options.path}');

        if (options.path == '/api/v1/pos/carts') {
          expect(options.data, <String, dynamic>{});
          return ResponseBody.fromString(
            jsonEncode({'id': 'cart-123'}),
            201,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }

        if (options.path == '/api/v1/pos/carts/cart-123/items') {
          expect(options.data, {
            'productId': 'prod-1',
            'productVariantId': 'var-1',
            'quantity': 2,
          });
          return ResponseBody.fromString(
            jsonEncode({'id': 'cart-123'}),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }

        if (options.path == '/api/v1/pos/carts/cart-123/checkout') {
          expect(options.data['paymentMethod'], 2);
          return ResponseBody.fromString(
            jsonEncode({
              'orderId': 'ord-999',
              'checkoutId': 'chk-999',
              'orderNumber': 'WVZ-POS-999',
              'invoiceNumber': 'INV-20261130-WVZ-POS-999',
              'paymentId': 'pay-999',
              'paymentStatus': 'Captured',
              'orderStatus': 'Placed',
              'subtotal': 998.0,
              'taxTotal': 0.0,
              'grandTotal': 998.0,
              'invoiceUrl': '/api/v1/pos/ord-999/invoice',
              'paymentMethodLabel': 'Cash (Counter)',
            }),
            201,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }

        throw StateError('Unexpected call: ${options.method} ${options.path}');
      });

      final result = await dataSource.processPosSale(
        customer: PosCustomerModel.walkIn,
        items: const [
          PosCartItemModel(
            productVariantId: 'var-1',
            productId: 'prod-1',
            sku: 'SKU-1',
            productName: 'Headphones',
            variantName: 'Black',
            unitPrice: 499.0,
            quantity: 2,
          ),
        ],
        paymentMethod: 2,
        paymentMethodName: 'Cash',
      );

      expect(calls, [
        'POST /api/v1/pos/carts',
        'POST /api/v1/pos/carts/cart-123/items',
        'POST /api/v1/pos/carts/cart-123/checkout',
      ]);
      expect(result.orderId, 'ord-999');
      expect(result.orderNumber, 'WVZ-POS-999');
      expect(result.invoiceNumber, 'INV-20261130-WVZ-POS-999');
      expect(result.paymentStatus, 'Captured');
      expect(result.paymentMethodName, 'Cash (Counter)');
      expect(result.grandTotal, 998.0);
    });
  });
}
