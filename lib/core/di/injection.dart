import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:get_it/get_it.dart';

import '../config/api_config.dart';
import '../network/auth_interceptor.dart';
import '../storage/secure_storage_service.dart';

import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_cubit.dart';

import '../../features/store_context/data/datasources/store_remote_datasource.dart';
import '../../features/store_context/data/repositories/store_repository_impl.dart';
import '../../features/store_context/domain/repositories/store_repository.dart';
import '../../features/store_context/presentation/bloc/store_context_cubit.dart';

import '../../features/analytics/data/datasources/analytics_remote_datasource.dart';
import '../../features/analytics/data/repositories/analytics_repository_impl.dart';
import '../../features/analytics/data/services/analytics_csv_export_service.dart';
import '../../features/analytics/domain/repositories/analytics_repository.dart';
import '../../features/analytics/presentation/bloc/sales_cubit.dart';
import '../../features/analytics/presentation/bloc/product_performance_cubit.dart';
import '../../features/analytics/presentation/bloc/category_brand_cubit.dart';
import '../../features/analytics/presentation/bloc/customer_analytics_cubit.dart';
import '../../features/analytics/presentation/bloc/inventory_report_cubit.dart';
import '../../features/business_dashboard/presentation/bloc/merchant_dashboard_cubit.dart';
import '../../features/merchant_notifications/data/datasources/notification_remote_datasource.dart';
import '../../features/merchant_notifications/data/repositories/notification_repository_impl.dart';
import '../../features/merchant_notifications/domain/repositories/notification_repository.dart';
import '../../features/merchant_notifications/presentation/bloc/merchant_notifications_cubit.dart';
import '../../features/merchant_support/data/datasources/merchant_support_remote_datasource.dart';
import '../../features/merchant_support/data/repositories/merchant_support_repository_impl.dart';
import '../../features/merchant_support/domain/repositories/merchant_support_repository.dart';
import '../../features/merchant_support/presentation/bloc/merchant_support_detail_cubit.dart';
import '../../features/merchant_support/presentation/bloc/merchant_support_list_cubit.dart';
import '../../features/catalog/data/datasources/catalog_remote_datasource.dart';
import '../../features/catalog/data/repositories/catalog_repository_impl.dart';
import '../../features/catalog/domain/repositories/catalog_repository.dart';
import '../../features/catalog/presentation/bloc/catalog_cubit.dart';
import '../../features/catalog/presentation/bloc/product_details_cubit.dart';
import '../../features/catalog/presentation/bloc/product_list_cubit.dart';
import '../../features/cart/data/datasources/cart_remote_datasource.dart';
import '../../features/cart/data/repositories/cart_repository_impl.dart';
import '../../features/cart/domain/repositories/cart_repository.dart';
import '../../features/cart/presentation/bloc/cart_cubit.dart';
import '../../features/wishlist/data/datasources/wishlist_remote_datasource.dart';
import '../../features/wishlist/data/repositories/wishlist_repository_impl.dart';
import '../../features/wishlist/domain/repositories/wishlist_repository.dart';
import '../../features/wishlist/presentation/bloc/wishlist_cubit.dart';
import '../../features/customer_addresses/data/datasources/customer_address_remote_datasource.dart';
import '../../features/customer_addresses/data/repositories/customer_address_repository_impl.dart';
import '../../features/customer_addresses/domain/repositories/customer_address_repository.dart';
import '../../features/customer_addresses/presentation/bloc/customer_address_cubit.dart';
import '../../features/customer_orders/data/datasources/customer_order_remote_datasource.dart';
import '../../features/customer_orders/data/repositories/customer_order_repository_impl.dart';
import '../../features/customer_orders/domain/repositories/customer_order_repository.dart';
import '../../features/customer_orders/presentation/bloc/customer_order_detail_cubit.dart';
import '../../features/customer_support/data/datasources/customer_support_remote_datasource.dart';
import '../../features/customer_support/data/repositories/customer_support_repository_impl.dart';
import '../../features/customer_support/domain/repositories/customer_support_repository.dart';
import '../../features/customer_support/presentation/bloc/customer_support_cubit.dart';

import '../../features/merchant_products/data/datasources/merchant_product_remote_datasource.dart';
import '../../features/merchant_products/data/repositories/merchant_product_repository_impl.dart';
import '../../features/merchant_products/domain/repositories/merchant_product_repository.dart';
import '../../features/merchant_products/presentation/bloc/merchant_product_form_cubit.dart';
import '../../features/merchant_products/presentation/bloc/merchant_category_form_cubit.dart';
import '../../features/merchant_products/presentation/bloc/merchant_brand_form_cubit.dart';
import '../../features/merchant_products/presentation/bloc/merchant_stock_cubit.dart';

import '../../features/merchant_orders/data/datasources/merchant_order_remote_datasource.dart';
import '../../features/merchant_orders/data/repositories/merchant_order_repository_impl.dart';
import '../../features/merchant_orders/domain/repositories/merchant_order_repository.dart';
import '../../features/merchant_orders/presentation/bloc/merchant_order_detail_cubit.dart';
import '../../features/merchant_orders/presentation/bloc/merchant_order_list_cubit.dart';

import '../../features/merchant_returns/data/datasources/merchant_return_remote_datasource.dart';
import '../../features/merchant_returns/data/repositories/merchant_return_repository_impl.dart';
import '../../features/merchant_returns/domain/repositories/merchant_return_repository.dart';
import '../../features/merchant_returns/presentation/bloc/merchant_return_list_cubit.dart';
import '../../features/merchant_returns/presentation/bloc/merchant_return_detail_cubit.dart';

import '../../features/pos/data/datasources/pos_remote_datasource.dart';
import '../../features/pos/data/repositories/pos_repository_impl.dart';
import '../../features/pos/domain/repositories/pos_repository.dart';
import '../../features/pos/presentation/bloc/pos_cubit.dart';

import '../../features/merchant_customers/data/datasources/merchant_customer_remote_datasource.dart';
import '../../features/merchant_customers/data/repositories/merchant_customer_repository_impl.dart';
import '../../features/merchant_customers/domain/repositories/merchant_customer_repository.dart';
import '../../features/merchant_customers/presentation/bloc/merchant_customer_detail_cubit.dart';
import '../../features/merchant_customers/presentation/bloc/merchant_customer_list_cubit.dart';

import '../../features/merchant_settings/data/datasources/merchant_settings_remote_datasource.dart';
import '../../features/merchant_settings/data/repositories/merchant_settings_repository_impl.dart';
import '../../features/merchant_settings/domain/repositories/merchant_settings_repository.dart';
import '../../features/merchant_settings/presentation/cubit/merchant_settings_cubit.dart';
import '../../features/merchant_theme/data/datasources/merchant_theme_remote_datasource.dart';
import '../../features/merchant_theme/data/repositories/merchant_theme_repository_impl.dart';
import '../../features/merchant_theme/domain/repositories/merchant_theme_repository.dart';
import '../../features/merchant_theme/presentation/cubit/merchant_theme_cubit.dart';
import '../../features/merchant_onboarding/data/datasources/merchant_onboarding_remote_datasource.dart';
import '../../features/merchant_onboarding/data/repositories/merchant_onboarding_repository_impl.dart';
import '../../features/merchant_onboarding/domain/repositories/merchant_onboarding_repository.dart';
import '../../features/merchant_onboarding/presentation/bloc/merchant_onboarding_cubit.dart';

import '../../features/merchant_staff/data/datasources/merchant_staff_remote_datasource.dart';
import '../../features/merchant_staff/data/repositories/merchant_staff_repository_impl.dart';
import '../../features/merchant_staff/domain/repositories/merchant_staff_repository.dart';
import '../../features/merchant_staff/presentation/bloc/merchant_staff_detail_cubit.dart';
import '../../features/merchant_staff/presentation/bloc/merchant_staff_list_cubit.dart';

import '../../features/merchant_purchases/data/datasources/merchant_purchases_remote_datasource.dart';
import '../../features/merchant_purchases/data/repositories/merchant_purchases_repository_impl.dart';
import '../../features/merchant_purchases/domain/repositories/merchant_purchases_repository.dart';
import '../../features/merchant_purchases/presentation/bloc/merchant_supplier_cubit.dart';
import '../../features/merchant_purchases/presentation/bloc/merchant_purchase_cubit.dart';
import '../../features/merchant_purchases/presentation/bloc/merchant_purchase_detail_cubit.dart';
import '../../features/merchant_purchases/presentation/bloc/stock_movement_cubit.dart';

import '../../features/customer_onboarding/data/datasources/customer_remote_datasource.dart';
import '../../features/customer_onboarding/domain/repositories/customer_onboarding_repository.dart';
import '../../features/customer_onboarding/presentation/bloc/customer_onboarding_cubit.dart';

import '../../features/merchant_promotions/data/datasources/merchant_promotions_remote_datasource.dart';
import '../../features/merchant_promotions/data/repositories/merchant_promotions_repository_impl.dart';
import '../../features/merchant_promotions/domain/repositories/merchant_promotions_repository.dart';
import '../../features/merchant_promotions/presentation/bloc/merchant_promotion_detail_cubit.dart';
import '../../features/merchant_promotions/presentation/bloc/merchant_promotions_cubit.dart';

import '../../features/merchant_reviews/data/datasources/merchant_reviews_remote_datasource.dart';
import '../../features/merchant_reviews/data/repositories/merchant_reviews_repository_impl.dart';
import '../../features/merchant_reviews/domain/repositories/merchant_reviews_repository.dart';
import '../../features/merchant_reviews/presentation/bloc/merchant_review_detail_cubit.dart';
import '../../features/merchant_reviews/presentation/bloc/merchant_reviews_cubit.dart';

import '../../features/merchant_banners/data/datasources/merchant_banners_remote_datasource.dart';
import '../../features/merchant_banners/data/repositories/merchant_banners_repository_impl.dart';
import '../../features/merchant_banners/domain/repositories/merchant_banners_repository.dart';
import '../../features/merchant_banners/presentation/bloc/merchant_banner_detail_cubit.dart';
import '../../features/merchant_banners/presentation/bloc/merchant_banners_cubit.dart';

final GetIt sl = GetIt.instance;

void setupCoreInjection({
  ApiConfig? config,
  SecureStorageService? storageService,
  Dio? dioInstance,
  void Function()? onSessionExpired,
}) {
  // 1. Register ApiConfig
  if (!sl.isRegistered<ApiConfig>()) {
    sl.registerLazySingleton<ApiConfig>(() => config ?? const ApiConfig());
  }

  // 2. Register SecureStorageService
  if (!sl.isRegistered<SecureStorageService>()) {
    sl.registerLazySingleton<SecureStorageService>(
      () => storageService ?? SecureStorageServiceImpl(),
    );
  }

  // 3. Register Dio Core Client
  if (!sl.isRegistered<Dio>()) {
    sl.registerLazySingleton<Dio>(() {
      if (dioInstance != null) return dioInstance;

      final apiConfig = sl<ApiConfig>();
      final dio = Dio(
        BaseOptions(
          baseUrl: apiConfig.baseUrl,
          connectTimeout: apiConfig.connectTimeout,
          receiveTimeout: apiConfig.receiveTimeout,
          sendTimeout: apiConfig.sendTimeout,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      // Dedicated refresh Dio instance without interceptor to prevent recursion
      final refreshDio = Dio(
        BaseOptions(
          baseUrl: apiConfig.baseUrl,
          connectTimeout: apiConfig.connectTimeout,
          receiveTimeout: apiConfig.receiveTimeout,
          sendTimeout: apiConfig.sendTimeout,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      // Development self-signed SSL certificate bypass
      if (apiConfig.allowSelfSignedCertificate) {
        final adapter = IOHttpClientAdapter(
          createHttpClient: () {
            final client = HttpClient();
            client.badCertificateCallback =
                (X509Certificate cert, String host, int port) => true;
            return client;
          },
        );
        dio.httpClientAdapter = adapter;
        refreshDio.httpClientAdapter = adapter;
      }

      // Add AuthInterceptor to primary Dio client
      dio.interceptors.add(
        AuthInterceptor(
          secureStorage: sl<SecureStorageService>(),
          refreshDio: refreshDio,
          onSessionExpired: onSessionExpired,
        ),
      );

      return dio;
    });
  }
}

void setupAnalyticsInjection({Dio? dioInstance}) {
  // Ensure core injection is initialized first
  setupCoreInjection(dioInstance: dioInstance);

  // Register Analytics Remote Data Source
  if (!sl.isRegistered<AnalyticsRemoteDataSource>()) {
    sl.registerLazySingleton<AnalyticsRemoteDataSource>(
      () => AnalyticsRemoteDataSourceImpl(dio: sl<Dio>()),
    );
  }

  // Register Analytics Repository
  if (!sl.isRegistered<AnalyticsRepository>()) {
    sl.registerLazySingleton<AnalyticsRepository>(
      () => AnalyticsRepositoryImpl(
        remoteDataSource: sl<AnalyticsRemoteDataSource>(),
      ),
    );
  }

  // Register Analytics CSV Export Service
  if (!sl.isRegistered<AnalyticsCsvExportService>()) {
    sl.registerLazySingleton<AnalyticsCsvExportService>(
      () => AnalyticsCsvExportServiceImpl(),
    );
  }

  // Register Analytics Cubits
  if (!sl.isRegistered<SalesCubit>()) {
    sl.registerFactory<SalesCubit>(
      () => SalesCubit(repository: sl<AnalyticsRepository>()),
    );
  }

  if (!sl.isRegistered<ProductPerformanceCubit>()) {
    sl.registerFactory<ProductPerformanceCubit>(
      () => ProductPerformanceCubit(repository: sl<AnalyticsRepository>()),
    );
  }

  if (!sl.isRegistered<CategoryBrandCubit>()) {
    sl.registerFactory<CategoryBrandCubit>(
      () => CategoryBrandCubit(repository: sl<AnalyticsRepository>()),
    );
  }

  if (!sl.isRegistered<CustomerAnalyticsCubit>()) {
    sl.registerFactory<CustomerAnalyticsCubit>(
      () => CustomerAnalyticsCubit(repository: sl<AnalyticsRepository>()),
    );
  }

  if (!sl.isRegistered<InventoryReportCubit>()) {
    sl.registerFactory<InventoryReportCubit>(
      () => InventoryReportCubit(repository: sl<AnalyticsRepository>()),
    );
  }

  if (!sl.isRegistered<MerchantDashboardCubit>()) {
    sl.registerFactory<MerchantDashboardCubit>(
      () => MerchantDashboardCubit(repository: sl<AnalyticsRepository>()),
    );
  }
}

void setupAuthInjection({Dio? dioInstance}) {
  setupCoreInjection(dioInstance: dioInstance);

  if (!sl.isRegistered<AuthRemoteDataSource>()) {
    sl.registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(dio: sl<Dio>()),
    );
  }

  if (!sl.isRegistered<AuthRepository>()) {
    sl.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        remoteDataSource: sl<AuthRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<AuthCubit>()) {
    sl.registerLazySingleton<AuthCubit>(
      () => AuthCubit(
        repository: sl<AuthRepository>(),
        secureStorage: sl<SecureStorageService>(),
      ),
    );
  }
}

void setupStoreContextInjection({Dio? dioInstance}) {
  setupCoreInjection(dioInstance: dioInstance);

  if (!sl.isRegistered<StoreRemoteDataSource>()) {
    sl.registerLazySingleton<StoreRemoteDataSource>(
      () => StoreRemoteDataSourceImpl(dio: sl<Dio>()),
    );
  }

  if (!sl.isRegistered<StoreRepository>()) {
    sl.registerLazySingleton<StoreRepository>(
      () => StoreRepositoryImpl(
        remoteDataSource: sl<StoreRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<StoreContextCubit>()) {
    sl.registerLazySingleton<StoreContextCubit>(
      () => StoreContextCubit(
        repository: sl<StoreRepository>(),
        secureStorage: sl<SecureStorageService>(),
      ),
    );
  }
}

void setupCatalogInjection({Dio? dioInstance}) {
  setupCoreInjection(dioInstance: dioInstance);

  if (!sl.isRegistered<CatalogRemoteDataSource>()) {
    sl.registerLazySingleton<CatalogRemoteDataSource>(
      () => CatalogRemoteDataSourceImpl(dio: sl<Dio>()),
    );
  }

  if (!sl.isRegistered<CatalogRepository>()) {
    sl.registerLazySingleton<CatalogRepository>(
      () => CatalogRepositoryImpl(
        remoteDataSource: sl<CatalogRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<CatalogCubit>()) {
    sl.registerFactory<CatalogCubit>(
      () => CatalogCubit(repository: sl<CatalogRepository>()),
    );
  }

  if (!sl.isRegistered<ProductListCubit>()) {
    sl.registerFactory<ProductListCubit>(
      () => ProductListCubit(repository: sl<CatalogRepository>()),
    );
  }

  if (!sl.isRegistered<ProductDetailsCubit>()) {
    sl.registerFactory<ProductDetailsCubit>(
      () => ProductDetailsCubit(repository: sl<CatalogRepository>()),
    );
  }
}

void setupCartInjection({Dio? dioInstance}) {
  setupCoreInjection(dioInstance: dioInstance);

  if (!sl.isRegistered<CartRemoteDataSource>()) {
    sl.registerLazySingleton<CartRemoteDataSource>(
      () => CartRemoteDataSourceImpl(dio: sl<Dio>()),
    );
  }

  if (!sl.isRegistered<CartRepository>()) {
    sl.registerLazySingleton<CartRepository>(
      () => CartRepositoryImpl(
        remoteDataSource: sl<CartRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<CartCubit>()) {
    sl.registerFactory<CartCubit>(
      () => CartCubit(repository: sl<CartRepository>()),
    );
  }
}

void setupWishlistInjection({Dio? dioInstance}) {
  setupCoreInjection(dioInstance: dioInstance);

  if (!sl.isRegistered<WishlistRemoteDataSource>()) {
    sl.registerLazySingleton<WishlistRemoteDataSource>(
      () => WishlistRemoteDataSourceImpl(dio: sl<Dio>()),
    );
  }

  if (!sl.isRegistered<WishlistRepository>()) {
    sl.registerLazySingleton<WishlistRepository>(
      () => WishlistRepositoryImpl(
        remoteDataSource: sl<WishlistRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<WishlistCubit>()) {
    sl.registerFactory<WishlistCubit>(
      () => WishlistCubit(repository: sl<WishlistRepository>()),
    );
  }
}

void setupMerchantProductsInjection({Dio? dioInstance}) {
  if (!sl.isRegistered<MerchantProductRemoteDataSource>()) {
    sl.registerLazySingleton<MerchantProductRemoteDataSource>(
      () => MerchantProductRemoteDataSourceImpl(dio: dioInstance ?? sl<Dio>()),
    );
  }

  if (!sl.isRegistered<MerchantProductRepository>()) {
    sl.registerLazySingleton<MerchantProductRepository>(
      () => MerchantProductRepositoryImpl(
        remoteDataSource: sl<MerchantProductRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<MerchantProductFormCubit>()) {
    sl.registerFactory<MerchantProductFormCubit>(
      () => MerchantProductFormCubit(repository: sl<MerchantProductRepository>()),
    );
  }

  if (!sl.isRegistered<MerchantCategoryFormCubit>()) {
    sl.registerFactory<MerchantCategoryFormCubit>(
      () => MerchantCategoryFormCubit(repository: sl<CatalogRepository>()),
    );
  }

  if (!sl.isRegistered<MerchantBrandFormCubit>()) {
    sl.registerFactory<MerchantBrandFormCubit>(
      () => MerchantBrandFormCubit(repository: sl<CatalogRepository>()),
    );
  }

  if (!sl.isRegistered<MerchantStockCubit>()) {
    sl.registerFactory<MerchantStockCubit>(
      () => MerchantStockCubit(repository: sl<MerchantProductRepository>()),
    );
  }
}

/// Registers Merchant Orders feature dependencies.
void setupMerchantOrdersInjection({Dio? dioInstance}) {
  if (!sl.isRegistered<MerchantOrderRemoteDataSource>()) {
    sl.registerLazySingleton<MerchantOrderRemoteDataSource>(
      () => MerchantOrderRemoteDataSourceImpl(dio: dioInstance ?? sl<Dio>()),
    );
  }

  if (!sl.isRegistered<MerchantOrderRepository>()) {
    sl.registerLazySingleton<MerchantOrderRepository>(
      () => MerchantOrderRepositoryImpl(
        remoteDataSource: sl<MerchantOrderRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<MerchantOrderListCubit>()) {
    sl.registerFactory<MerchantOrderListCubit>(
      () => MerchantOrderListCubit(repository: sl<MerchantOrderRepository>()),
    );
  }

  if (!sl.isRegistered<MerchantOrderDetailCubit>()) {
    sl.registerFactory<MerchantOrderDetailCubit>(
      () => MerchantOrderDetailCubit(repository: sl<MerchantOrderRepository>()),
    );
  }
}

/// Registers POS feature dependencies.
void setupPosInjection({Dio? dioInstance}) {
  if (!sl.isRegistered<PosRemoteDataSource>()) {
    sl.registerLazySingleton<PosRemoteDataSource>(
      () => PosRemoteDataSourceImpl(dio: dioInstance ?? sl<Dio>()),
    );
  }

  if (!sl.isRegistered<PosRepository>()) {
    sl.registerLazySingleton<PosRepository>(
      () => PosRepositoryImpl(
        remoteDataSource: sl<PosRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<PosCubit>()) {
    sl.registerFactory<PosCubit>(
      () => PosCubit(repository: sl<PosRepository>()),
    );
  }
}

/// Registers Merchant Customers feature dependencies.
void setupMerchantCustomersInjection({Dio? dioInstance}) {
  if (!sl.isRegistered<MerchantCustomerRemoteDataSource>()) {
    sl.registerLazySingleton<MerchantCustomerRemoteDataSource>(
      () => MerchantCustomerRemoteDataSourceImpl(dio: dioInstance ?? sl<Dio>()),
    );
  }

  if (!sl.isRegistered<MerchantCustomerRepository>()) {
    sl.registerLazySingleton<MerchantCustomerRepository>(
      () => MerchantCustomerRepositoryImpl(
        remoteDataSource: sl<MerchantCustomerRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<MerchantCustomerListCubit>()) {
    sl.registerFactory<MerchantCustomerListCubit>(
      () => MerchantCustomerListCubit(repository: sl<MerchantCustomerRepository>()),
    );
  }

  if (!sl.isRegistered<MerchantCustomerDetailCubit>()) {
    sl.registerFactory<MerchantCustomerDetailCubit>(
      () => MerchantCustomerDetailCubit(repository: sl<MerchantCustomerRepository>()),
    );
  }
}

/// Registers Merchant Settings feature dependencies.
void setupMerchantSettingsInjection({Dio? dioInstance}) {
  if (!sl.isRegistered<MerchantSettingsRemoteDataSource>()) {
    sl.registerLazySingleton<MerchantSettingsRemoteDataSource>(
      () => MerchantSettingsRemoteDataSourceImpl(dio: dioInstance ?? sl<Dio>()),
    );
  }

  if (!sl.isRegistered<MerchantSettingsRepository>()) {
    sl.registerLazySingleton<MerchantSettingsRepository>(
      () => MerchantSettingsRepositoryImpl(
        remoteDataSource: sl<MerchantSettingsRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<MerchantSettingsCubit>()) {
    sl.registerFactory<MerchantSettingsCubit>(
      () => MerchantSettingsCubit(repository: sl<MerchantSettingsRepository>()),
    );
  }
}

/// Registers Merchant Theme Builder feature dependencies.
void setupMerchantThemeInjection({Dio? dioInstance}) {
  if (!sl.isRegistered<MerchantThemeRemoteDataSource>()) {
    sl.registerLazySingleton<MerchantThemeRemoteDataSource>(
      () => MerchantThemeRemoteDataSourceImpl(dio: dioInstance ?? sl<Dio>()),
    );
  }

  if (!sl.isRegistered<MerchantThemeRepository>()) {
    sl.registerLazySingleton<MerchantThemeRepository>(
      () => MerchantThemeRepositoryImpl(
        remoteDataSource: sl<MerchantThemeRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<MerchantThemeCubit>()) {
    sl.registerFactory<MerchantThemeCubit>(
      () => MerchantThemeCubit(repository: sl<MerchantThemeRepository>()),
    );
  }
}

void setupMerchantOnboardingInjection({Dio? dioInstance}) {
  if (!sl.isRegistered<MerchantOnboardingRemoteDataSource>()) {
    sl.registerLazySingleton<MerchantOnboardingRemoteDataSource>(
      () => MerchantOnboardingRemoteDataSourceImpl(dio: dioInstance ?? sl<Dio>()),
    );
  }

  if (!sl.isRegistered<MerchantOnboardingRepository>()) {
    sl.registerLazySingleton<MerchantOnboardingRepository>(
      () => MerchantOnboardingRepositoryImpl(
        remoteDataSource: sl<MerchantOnboardingRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<MerchantOnboardingCubit>()) {
    sl.registerFactory<MerchantOnboardingCubit>(
      () => MerchantOnboardingCubit(
        repository: sl<MerchantOnboardingRepository>(),
        themeRepository: sl<MerchantThemeRepository>(),
      ),
    );
  }
}

void setupMerchantStaffInjection({Dio? dioInstance}) {
  final dio = dioInstance ?? sl<Dio>();

  if (!sl.isRegistered<MerchantStaffRemoteDataSource>()) {
    sl.registerLazySingleton<MerchantStaffRemoteDataSource>(
      () => MerchantStaffRemoteDataSourceImpl(dio: dio),
    );
  }

  if (!sl.isRegistered<MerchantStaffRepository>()) {
    sl.registerLazySingleton<MerchantStaffRepository>(
      () => MerchantStaffRepositoryImpl(
        remoteDataSource: sl<MerchantStaffRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<MerchantStaffListCubit>()) {
    sl.registerFactory<MerchantStaffListCubit>(
      () => MerchantStaffListCubit(repository: sl<MerchantStaffRepository>()),
    );
  }

  if (!sl.isRegistered<MerchantStaffDetailCubit>()) {
    sl.registerFactory<MerchantStaffDetailCubit>(
      () => MerchantStaffDetailCubit(repository: sl<MerchantStaffRepository>()),
    );
  }
}

void setupMerchantPurchasesInjection({Dio? dioInstance}) {
  final dio = dioInstance ?? sl<Dio>();

  if (!sl.isRegistered<MerchantPurchasesRemoteDataSource>()) {
    sl.registerLazySingleton<MerchantPurchasesRemoteDataSource>(
      () => MerchantPurchasesRemoteDataSourceImpl(dio: dio),
    );
  }

  if (!sl.isRegistered<MerchantPurchasesRepository>()) {
    sl.registerLazySingleton<MerchantPurchasesRepository>(
      () => MerchantPurchasesRepositoryImpl(
        remoteDataSource: sl<MerchantPurchasesRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<MerchantSupplierCubit>()) {
    sl.registerFactory<MerchantSupplierCubit>(
      () => MerchantSupplierCubit(repository: sl<MerchantPurchasesRepository>()),
    );
  }

  if (!sl.isRegistered<MerchantPurchaseCubit>()) {
    sl.registerFactory<MerchantPurchaseCubit>(
      () => MerchantPurchaseCubit(repository: sl<MerchantPurchasesRepository>()),
    );
  }

  if (!sl.isRegistered<MerchantPurchaseDetailCubit>()) {
    sl.registerFactory<MerchantPurchaseDetailCubit>(
      () => MerchantPurchaseDetailCubit(repository: sl<MerchantPurchasesRepository>()),
    );
  }

  if (!sl.isRegistered<StockMovementCubit>()) {
    sl.registerFactory<StockMovementCubit>(
      () => StockMovementCubit(repository: sl<MerchantPurchasesRepository>()),
    );
  }
}

/// Root DI setup method calling core and feature setup.
void setupInjection({
  ApiConfig? config,
  SecureStorageService? storageService,
  Dio? dioInstance,
  void Function()? onSessionExpired,
}) {
  setupCoreInjection(
    config: config,
    storageService: storageService,
    dioInstance: dioInstance,
    onSessionExpired: onSessionExpired,
  );
  setupAnalyticsInjection(dioInstance: dioInstance);
  setupAuthInjection(dioInstance: dioInstance);
  setupCatalogInjection(dioInstance: dioInstance);
  setupCartInjection(dioInstance: dioInstance);
  setupWishlistInjection(dioInstance: dioInstance);
  setupMerchantProductsInjection(dioInstance: dioInstance);
  setupMerchantOrdersInjection(dioInstance: dioInstance);
  setupPosInjection(dioInstance: dioInstance);
  setupMerchantCustomersInjection(dioInstance: dioInstance);
  setupMerchantSettingsInjection(dioInstance: dioInstance);
  setupMerchantThemeInjection(dioInstance: dioInstance);
  setupMerchantOnboardingInjection(dioInstance: dioInstance);
  setupMerchantStaffInjection(dioInstance: dioInstance);
  setupMerchantPurchasesInjection(dioInstance: dioInstance);
  setupStoreContextInjection(dioInstance: dioInstance);
  setupMerchantReturnsInjection(dioInstance: dioInstance);
  setupCustomerOnboardingInjection(dioInstance: dioInstance);
  setupMerchantNotificationsInjection(dioInstance: dioInstance);
  setupMerchantSupportInjection(dioInstance: dioInstance);
  setupMerchantPromotionsInjection(dioInstance: dioInstance);
  setupMerchantReviewsInjection(dioInstance: dioInstance);
  setupMerchantBannersInjection(dioInstance: dioInstance);
  setupCustomerAddressInjection(dioInstance: dioInstance);
  setupCustomerOrderDetailInjection(dioInstance: dioInstance);
  setupCustomerSupportInjection(dioInstance: dioInstance);
}

void setupCustomerAddressInjection({Dio? dioInstance}) {
  if (!sl.isRegistered<CustomerAddressRemoteDataSource>()) {
    sl.registerLazySingleton<CustomerAddressRemoteDataSource>(
      () => CustomerAddressRemoteDataSourceImpl(dio: dioInstance ?? sl<Dio>()),
    );
  }
  if (!sl.isRegistered<CustomerAddressRepository>()) {
    sl.registerLazySingleton<CustomerAddressRepository>(
      () => CustomerAddressRepositoryImpl(remoteDataSource: sl<CustomerAddressRemoteDataSource>()),
    );
  }
  if (!sl.isRegistered<CustomerAddressCubit>()) {
    sl.registerFactory<CustomerAddressCubit>(
      () => CustomerAddressCubit(repository: sl<CustomerAddressRepository>()),
    );
  }
}

void setupCustomerOrderDetailInjection({Dio? dioInstance}) {
  if (!sl.isRegistered<CustomerOrderRemoteDataSource>()) {
    sl.registerLazySingleton<CustomerOrderRemoteDataSource>(
      () => CustomerOrderRemoteDataSourceImpl(dio: dioInstance ?? sl<Dio>()),
    );
  }
  if (!sl.isRegistered<CustomerOrderRepository>()) {
    sl.registerLazySingleton<CustomerOrderRepository>(
      () => CustomerOrderRepositoryImpl(remoteDataSource: sl<CustomerOrderRemoteDataSource>()),
    );
  }
  if (!sl.isRegistered<CustomerOrderDetailCubit>()) {
    sl.registerFactory<CustomerOrderDetailCubit>(
      () => CustomerOrderDetailCubit(repository: sl<CustomerOrderRepository>()),
    );
  }
}

void setupCustomerSupportInjection({Dio? dioInstance}) {
  if (!sl.isRegistered<CustomerSupportRemoteDataSource>()) {
    sl.registerLazySingleton<CustomerSupportRemoteDataSource>(
      () => CustomerSupportRemoteDataSourceImpl(dio: dioInstance ?? sl<Dio>()),
    );
  }
  if (!sl.isRegistered<CustomerSupportRepository>()) {
    sl.registerLazySingleton<CustomerSupportRepository>(
      () => CustomerSupportRepositoryImpl(remoteDataSource: sl<CustomerSupportRemoteDataSource>()),
    );
  }
  if (!sl.isRegistered<CustomerSupportCubit>()) {
    sl.registerFactory<CustomerSupportCubit>(
      () => CustomerSupportCubit(repository: sl<CustomerSupportRepository>()),
    );
  }
}

void setupMerchantSupportInjection({Dio? dioInstance}) {
  if (!sl.isRegistered<MerchantSupportRemoteDataSource>()) {
    sl.registerLazySingleton<MerchantSupportRemoteDataSource>(
      () => MerchantSupportRemoteDataSourceImpl(dio: dioInstance ?? sl<Dio>()),
    );
  }

  if (!sl.isRegistered<MerchantSupportRepository>()) {
    sl.registerLazySingleton<MerchantSupportRepository>(
      () => MerchantSupportRepositoryImpl(
        remoteDataSource: sl<MerchantSupportRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<MerchantSupportListCubit>()) {
    sl.registerLazySingleton<MerchantSupportListCubit>(
      () => MerchantSupportListCubit(
        repository: sl<MerchantSupportRepository>(),
      ),
    );
  }

  if (!sl.isRegistered<MerchantSupportDetailCubit>()) {
    sl.registerFactory<MerchantSupportDetailCubit>(
      () => MerchantSupportDetailCubit(
        repository: sl<MerchantSupportRepository>(),
      ),
    );
  }
}

void setupMerchantNotificationsInjection({Dio? dioInstance}) {
  if (!sl.isRegistered<NotificationRemoteDataSource>()) {
    sl.registerLazySingleton<NotificationRemoteDataSource>(
      () => NotificationRemoteDataSourceImpl(dio: dioInstance ?? sl<Dio>()),
    );
  }

  if (!sl.isRegistered<NotificationRepository>()) {
    sl.registerLazySingleton<NotificationRepository>(
      () => NotificationRepositoryImpl(
        remoteDataSource: sl<NotificationRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<MerchantNotificationsCubit>()) {
    sl.registerLazySingleton<MerchantNotificationsCubit>(
      () => MerchantNotificationsCubit(
        repository: sl<NotificationRepository>(),
      ),
    );
  }
}

void setupMerchantReturnsInjection({Dio? dioInstance}) {
  if (!sl.isRegistered<MerchantReturnRemoteDataSource>()) {
    sl.registerLazySingleton<MerchantReturnRemoteDataSource>(
      () => MerchantReturnRemoteDataSourceImpl(dio: dioInstance ?? sl<Dio>()),
    );
  }

  if (!sl.isRegistered<MerchantReturnRepository>()) {
    sl.registerLazySingleton<MerchantReturnRepository>(
      () => MerchantReturnRepositoryImpl(
        remoteDataSource: sl<MerchantReturnRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<MerchantReturnListCubit>()) {
    sl.registerFactory<MerchantReturnListCubit>(
      () => MerchantReturnListCubit(repository: sl<MerchantReturnRepository>()),
    );
  }

  if (!sl.isRegistered<MerchantReturnDetailCubit>()) {
    sl.registerFactory<MerchantReturnDetailCubit>(
      () => MerchantReturnDetailCubit(repository: sl<MerchantReturnRepository>()),
    );
  }
}

void setupCustomerOnboardingInjection({Dio? dioInstance}) {
  if (!sl.isRegistered<CustomerRemoteDataSource>()) {
    sl.registerLazySingleton<CustomerRemoteDataSource>(
      () => CustomerRemoteDataSourceImpl(dio: dioInstance ?? sl<Dio>()),
    );
  }

  if (!sl.isRegistered<CustomerOnboardingRepository>()) {
    sl.registerLazySingleton<CustomerOnboardingRepository>(
      () => CustomerOnboardingRepositoryImpl(
        remoteDataSource: sl<CustomerRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<CustomerOnboardingCubit>()) {
    sl.registerFactory<CustomerOnboardingCubit>(
      () => CustomerOnboardingCubit(repository: sl<CustomerOnboardingRepository>()),
    );
  }
}

void setupMerchantPromotionsInjection({Dio? dioInstance}) {
  if (!sl.isRegistered<MerchantPromotionsRemoteDataSource>()) {
    sl.registerLazySingleton<MerchantPromotionsRemoteDataSource>(
      () => MerchantPromotionsRemoteDataSourceImpl(dio: dioInstance ?? sl<Dio>()),
    );
  }

  if (!sl.isRegistered<MerchantPromotionsRepository>()) {
    sl.registerLazySingleton<MerchantPromotionsRepository>(
      () => MerchantPromotionsRepositoryImpl(
        remoteDataSource: sl<MerchantPromotionsRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<MerchantPromotionsCubit>()) {
    sl.registerLazySingleton<MerchantPromotionsCubit>(
      () => MerchantPromotionsCubit(
        repository: sl<MerchantPromotionsRepository>(),
      ),
    );
  }

  if (!sl.isRegistered<MerchantPromotionDetailCubit>()) {
    sl.registerFactory<MerchantPromotionDetailCubit>(
      () => MerchantPromotionDetailCubit(
        repository: sl<MerchantPromotionsRepository>(),
      ),
    );
  }
}

void setupMerchantReviewsInjection({Dio? dioInstance}) {
  if (!sl.isRegistered<MerchantReviewsRemoteDataSource>()) {
    sl.registerLazySingleton<MerchantReviewsRemoteDataSource>(
      () => MerchantReviewsRemoteDataSourceImpl(dio: dioInstance ?? sl<Dio>()),
    );
  }

  if (!sl.isRegistered<MerchantReviewsRepository>()) {
    sl.registerLazySingleton<MerchantReviewsRepository>(
      () => MerchantReviewsRepositoryImpl(
        remoteDataSource: sl<MerchantReviewsRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<MerchantReviewsCubit>()) {
    sl.registerLazySingleton<MerchantReviewsCubit>(
      () => MerchantReviewsCubit(
        repository: sl<MerchantReviewsRepository>(),
      ),
    );
  }

  if (!sl.isRegistered<MerchantReviewDetailCubit>()) {
    sl.registerFactory<MerchantReviewDetailCubit>(
      () => MerchantReviewDetailCubit(
        repository: sl<MerchantReviewsRepository>(),
      ),
    );
  }
}

void setupMerchantBannersInjection({Dio? dioInstance}) {
  if (!sl.isRegistered<MerchantBannersRemoteDataSource>()) {
    sl.registerLazySingleton<MerchantBannersRemoteDataSource>(
      () => MerchantBannersRemoteDataSourceImpl(dio: dioInstance ?? sl<Dio>()),
    );
  }

  if (!sl.isRegistered<MerchantBannersRepository>()) {
    sl.registerLazySingleton<MerchantBannersRepository>(
      () => MerchantBannersRepositoryImpl(
        remoteDataSource: sl<MerchantBannersRemoteDataSource>(),
      ),
    );
  }

  if (!sl.isRegistered<MerchantBannersCubit>()) {
    sl.registerLazySingleton<MerchantBannersCubit>(
      () => MerchantBannersCubit(
        repository: sl<MerchantBannersRepository>(),
      ),
    );
  }

  if (!sl.isRegistered<MerchantBannerDetailCubit>()) {
    sl.registerFactory<MerchantBannerDetailCubit>(
      () => MerchantBannerDetailCubit(
        repository: sl<MerchantBannersRepository>(),
      ),
    );
  }
}


