import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../analytics/data/models/paged_result_model.dart';
import '../../../catalog/data/models/paged_products_model.dart';
import '../../../catalog/data/models/product_model.dart';
import '../models/pos_cart_item_model.dart';
import '../models/pos_customer_model.dart';
import '../models/pos_sale_result_model.dart';

abstract class PosRemoteDataSource {
  Future<PagedResult<ProductModel>> searchProducts(String query, {int page = 1, int pageSize = 20});
  Future<List<PosCustomerModel>> getCustomers(String query);
  Future<PosSaleResultModel> processPosSale({
    required PosCustomerModel customer,
    required List<PosCartItemModel> items,
    required int paymentMethod,
    required String paymentMethodName,
  });
  Future<Uint8List> fetchPosInvoice(String id);
}

class PosRemoteDataSourceImpl implements PosRemoteDataSource {
  final Dio _dio;

  PosRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<PagedResult<ProductModel>> searchProducts(String query, {int page = 1, int pageSize = 20}) async {
    final response = await _dio.get(
      '/api/v1/catalog/products',
      queryParameters: {
        if (query.isNotEmpty) 'search': query,
        'includeInactive': false,
        'page': page,
        'pageSize': pageSize,
      },
    );

    final data = response.data as Map<String, dynamic>;
    if (data.containsKey('items') && !data.containsKey('data')) {
      final paged = PagedProductsModel.fromJson(data);
      final totalPages = paged.pageSize > 0
          ? (paged.totalCount / paged.pageSize).ceil()
          : 1;
      return PagedResult<ProductModel>(
        data: paged.items,
        pageNumber: paged.page,
        pageSize: paged.pageSize,
        totalCount: paged.totalCount,
        totalPages: totalPages,
        hasPreviousPage: paged.page > 1,
        hasNextPage: paged.hasNextPage,
      );
    }

    return PagedResult<ProductModel>.fromJson(
      data,
      (itemJson) => ProductModel.fromJson(itemJson),
    );
  }

  @override
  Future<List<PosCustomerModel>> getCustomers(String query) async {
    final response = await _dio.get(
      '/api/v1/customers',
      queryParameters: {
        if (query.isNotEmpty) 'search': query,
        'page': 1,
        'pageSize': 10,
      },
    );

    final rawData = response.data['data'] as List<dynamic>? ?? [];
    return rawData.map((item) => PosCustomerModel.fromJson(item as Map<String, dynamic>)).toList();
  }

  @override
  Future<PosSaleResultModel> processPosSale({
    required PosCustomerModel customer,
    required List<PosCartItemModel> items,
    required int paymentMethod,
    required String paymentMethodName,
  }) async {
    final isWalkIn =
        customer.id.isEmpty || customer.id == PosCustomerModel.walkIn.id;

    // 1. Create active POS cart (optional customerId for walk-in or named customer)
    final createCartResponse = await _dio.post(
      '/api/v1/pos/carts',
      data: {
        if (!isWalkIn) 'customerId': customer.id,
      },
    );
    final cartId = (createCartResponse.data as Map<String, dynamic>)['id'] as String;

    // 2. Add each item to the POS cart (server validates stock & resolves SKU/price)
    for (final item in items) {
      await _dio.post(
        '/api/v1/pos/carts/$cartId/items',
        data: {
          'productId': item.productId,
          'productVariantId': item.productVariantId,
          'quantity': item.quantity,
        },
      );
    }

    // 3. Complete POS checkout atomically (creates Order, Reservation, Payment, Tax Invoice)
    final checkoutResponse = await _dio.post(
      '/api/v1/pos/carts/$cartId/checkout',
      data: {
        'paymentMethod': paymentMethod,
        'notes': 'In-store POS checkout ($paymentMethodName)',
      },
    );

    return PosSaleResultModel.fromJson(
      checkoutResponse.data as Map<String, dynamic>,
      fallbackPaymentMethod: paymentMethod,
    );
  }

  @override
  Future<Uint8List> fetchPosInvoice(String id) async {
    final response = await _dio.get(
      '/api/v1/pos/$id/invoice',
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data as List<int>);
  }
}
