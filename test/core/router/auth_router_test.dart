import 'package:flutter_test/flutter_test.dart';
import 'package:wovzo_mobile/core/auth/auth_role.dart';
import 'package:wovzo_mobile/core/router/app_router.dart';
import 'package:wovzo_mobile/features/auth/data/models/user_model.dart';
import 'package:wovzo_mobile/features/auth/presentation/bloc/auth_state.dart';
import 'package:wovzo_mobile/features/store_context/presentation/bloc/store_context_state.dart';

void main() {
  group('Auth Router & Navigation Guard Tests', () {
    test('checkingSession state on startup does NOT redirect to /login prematurely', () {
      const state = AuthState.checkingSession();

      final redirect = AppRouter.handleRedirect(
        location: '/home',
        authState: state,
        isMocked: false,
      );

      expect(redirect, isNull);
    });

    test('unauthenticated user accessing protected /home is redirected to /login', () {
      const state = AuthState.unauthenticated();

      final redirect = AppRouter.handleRedirect(
        location: '/home',
        authState: state,
        isMocked: false,
      );

      expect(redirect, '/login');
    });

    test('authenticated user accessing /login is redirected to /store-discovery', () {
      const state = AuthState.authenticated(
        UserModel(userId: 'u1', role: 'Customer'),
      );

      final redirect = AppRouter.handleRedirect(
        location: '/login',
        authState: state,
        isMocked: false,
        storeContextState: const StoreContextLoaded(availableStores: [], activeStoreId: null, activeStore: null),
      );

      expect(redirect, '/store-discovery');
    });

    test('authenticated user accessing /otp-verify is redirected to /store-discovery', () {
      const state = AuthState.authenticated(
        UserModel(userId: 'u1', role: 'Customer'),
      );

      final redirect = AppRouter.handleRedirect(
        location: '/otp-verify',
        authState: state,
        isMocked: false,
        storeContextState: const StoreContextLoaded(availableStores: [], activeStoreId: null, activeStore: null),
      );

      expect(redirect, '/store-discovery');
    });

    test('authenticated Customer on /home with null activeStoreId is redirected to /store-discovery', () {
      const state = AuthState.authenticated(
        UserModel(userId: 'u1', role: 'Customer'),
      );

      final redirect = AppRouter.handleRedirect(
        location: '/home',
        authState: state,
        isMocked: false,
        storeContextState: const StoreContextLoaded(availableStores: [], activeStoreId: null, activeStore: null),
      );

      expect(redirect, '/store-discovery');
    });

    test('authenticated user accessing /home is allowed (no redirect)', () {
      const state = AuthState.authenticated(
        UserModel(userId: 'u1', role: 'Customer'),
      );

      final redirect = AppRouter.handleRedirect(
        location: '/home',
        authState: state,
        isMocked: false,
      );

      expect(redirect, isNull);
    });

    test('Customer role accessing /analytics is redirected to /unauthorized', () {
      const state = AuthState.authenticated(
        UserModel(userId: 'u1', role: 'Customer'),
      );

      final redirect = AppRouter.handleRedirect(
        location: '/analytics',
        authState: state,
        isMocked: false,
        storeContextState: const StoreContextLoaded(availableStores: [], activeStoreId: null, activeStore: null),
      );

      expect(redirect, '/unauthorized');
    });

    test('Admin role accessing /analytics is allowed (no redirect)', () {
      const state = AuthState.authenticated(
        UserModel(userId: 'u1', role: 'Admin'),
      );

      final redirect = AppRouter.handleRedirect(
        location: '/analytics',
        authState: state,
        isMocked: false,
      );

      expect(redirect, isNull);
    });

    test('SuperAdmin role accessing /analytics is allowed (no redirect)', () {
      const state = AuthState.authenticated(
        UserModel(userId: 'u1', role: 'SuperAdmin'),
      );

      final redirect = AppRouter.handleRedirect(
        location: '/analytics/sales',
        authState: state,
        isMocked: false,
      );

      expect(redirect, isNull);
    });

    test('StoreManager role accessing /analytics is allowed (no redirect)', () {
      const state = AuthState.authenticated(
        UserModel(userId: 'u1', role: 'StoreManager'),
      );

      final redirect = AppRouter.handleRedirect(
        location: '/analytics/inventory',
        authState: state,
        isMocked: false,
      );

      expect(redirect, isNull);
    });

    test('Support role accessing /business/orders is allowed, but /business/settings and /analytics redirect to /unauthorized', () {
      const state = AuthState.authenticated(
        UserModel(userId: 'u1', role: 'Support'),
      );

      expect(
        AppRouter.guardBusinessRoute(
          location: '/business/orders',
          isAuthenticated: true,
          userRole: AppRole.support,
        ),
        isNull,
      );

      expect(
        AppRouter.guardBusinessRoute(
          location: '/business/settings',
          isAuthenticated: true,
          userRole: AppRole.support,
        ),
        '/unauthorized',
      );

      expect(
        AppRouter.handleRedirect(
          location: '/analytics',
          authState: state,
          isMocked: false,
          storeContextState: const StoreContextLoaded(availableStores: [], activeStoreId: null, activeStore: null),
        ),
        '/unauthorized',
      );
    });

    test('Unknown role when authenticated redirects to /unauthorized', () {
      const state = AuthState.authenticated(
        UserModel(userId: 'u1', role: 'UnknownRole'),
      );

      final redirect = AppRouter.handleRedirect(
        location: '/business/dashboard',
        authState: state,
        isMocked: false,
      );

      expect(redirect, '/unauthorized');
    });

    test('mocked router compatibility mode preserves Analytics route guards', () {
      expect(
        AppRouter.guardAnalyticsRoute(
          location: '/analytics',
          isAuthenticated: false,
          userRole: null,
        ),
        '/login',
      );

      expect(
        AppRouter.guardAnalyticsRoute(
          location: '/analytics',
          isAuthenticated: true,
          userRole: AppRole.customer,
        ),
        '/unauthorized',
      );

      expect(
        AppRouter.guardAnalyticsRoute(
          location: '/analytics',
          isAuthenticated: true,
          userRole: AppRole.admin,
        ),
        isNull,
      );
    });
  });
}
