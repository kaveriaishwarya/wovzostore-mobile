import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wovzo_mobile/core/di/injection.dart';
import 'package:wovzo_mobile/features/auth/data/models/user_model.dart';
import 'package:wovzo_mobile/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:wovzo_mobile/features/auth/presentation/bloc/auth_state.dart';
import 'package:wovzo_mobile/features/auth/presentation/screens/customer_profile_screen.dart';
import 'package:wovzo_mobile/features/cart/domain/repositories/cart_repository.dart';
import 'package:wovzo_mobile/features/cart/data/models/cart_model.dart';
import 'package:wovzo_mobile/features/cart/data/models/add_cart_item_request_model.dart';
import 'package:wovzo_mobile/features/cart/presentation/bloc/cart_cubit.dart';
import 'package:wovzo_mobile/features/cart/presentation/screens/cart_screen.dart';
import 'package:wovzo_mobile/features/home/presentation/screens/customer_shell.dart';
import 'package:wovzo_mobile/features/store_context/presentation/bloc/store_context_cubit.dart';
import 'package:wovzo_mobile/features/store_context/presentation/bloc/store_context_state.dart';
import 'package:wovzo_mobile/features/store_context/data/models/store_dto.dart';
import 'package:dio/dio.dart';

class MockCartRepository implements CartRepository {
  @override
  Future<CartModel> getCart() async => const CartModel(
        id: 'cart-1',
        customerId: 'cust-1',
        status: 0,
        totalQuantity: 0,
        subtotal: 0.0,
        discountTotal: 0.0,
        grandTotal: 0.0,
        items: [],
      );

  @override
  Future<CartModel> addCartItem(AddCartItemRequestModel request) async => getCart();

  @override
  Future<CartModel> updateCartItemQuantity({required String productVariantId, required int quantity}) async => getCart();

  @override
  Future<CartModel> removeCartItem({required String productVariantId}) async => getCart();

  @override
  Future<CartModel> clearCart() async => getCart();
}

class MockStoreContextCubit extends Cubit<StoreContextState> implements StoreContextCubit {
  MockStoreContextCubit()
      : super(const StoreContextLoaded(
          availableStores: [StoreDto(id: 's-1', name: 'Test Store', slug: 'test-store', role: 'Customer')],
          activeStoreId: 's-1',
          activeStore: StoreDto(id: 's-1', name: 'Test Store', slug: 'test-store', role: 'Customer'),
        ));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockAuthCubit extends Cubit<AuthState> implements AuthCubit {
  MockAuthCubit()
      : super(const AuthState(
          status: AuthStatus.authenticated,
          user: UserModel(
            userId: 'u-1',
            email: 'customer@example.com',
            phoneNumber: '+919876543210',
            role: 'Customer',
          ),
        ));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() async {
    await sl.reset();
    sl.registerLazySingleton<CartRepository>(() => MockCartRepository());
    sl.registerFactory<CartCubit>(() => CartCubit(repository: sl<CartRepository>()));
    sl.registerFactory<StoreContextCubit>(() => MockStoreContextCubit());
    sl.registerFactory<AuthCubit>(() => MockAuthCubit());
    sl.registerLazySingleton<Dio>(() => Dio());
  });

  tearDown(() async {
    await sl.reset();
  });

  group('Customer Screens Widget Smoke Tests', () {
    testWidgets('CustomerShell renders 5 bottom navigation items', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<CartCubit>(
            create: (_) => sl<CartCubit>(),
            child: const CustomerShell(
              child: Center(child: Text('Shell Content')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Shell Content'), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Categories'), findsOneWidget);
      expect(find.text('Cart'), findsOneWidget);
      expect(find.text('Orders'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('CartScreen renders empty cart state when cart has 0 items', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<CartCubit>(
            create: (_) => sl<CartCubit>(),
            child: const CartScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('My Cart'), findsOneWidget);
      expect(find.text('Your cart is empty'), findsOneWidget);
      expect(find.text('Explore Products'), findsOneWidget);
    });

    testWidgets('CustomerProfileScreen renders customer account info and logout button', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MultiBlocProvider(
            providers: [
              BlocProvider<AuthCubit>(create: (_) => sl<AuthCubit>()),
              BlocProvider<StoreContextCubit>(create: (_) => sl<StoreContextCubit>()),
            ],
            child: const CustomerProfileScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('My Profile'), findsOneWidget);
      expect(find.text('+919876543210'), findsOneWidget);
      expect(find.text('Customer Account'), findsOneWidget);
      expect(find.text('Sign Out'), findsOneWidget);
      expect(find.text('My Orders'), findsOneWidget);
    });
  });
}
