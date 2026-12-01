import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wovzo_mobile/features/wishlist/data/models/add_wishlist_item_request_model.dart';
import 'package:wovzo_mobile/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:wovzo_mobile/features/wishlist/data/models/wishlist_model.dart';
import 'package:wovzo_mobile/features/wishlist/domain/repositories/wishlist_repository.dart';
import 'package:wovzo_mobile/features/wishlist/presentation/bloc/wishlist_cubit.dart';
import 'package:wovzo_mobile/features/wishlist/presentation/screens/wishlist_screen.dart';

class _FakeWishlistRepository implements WishlistRepository {
  WishlistModel wishlistToReturn;
  bool shouldThrow;

  _FakeWishlistRepository({required this.wishlistToReturn, this.shouldThrow = false});

  @override
  Future<WishlistModel> getWishlist() async {
    if (shouldThrow) throw Exception('Network failure');
    return wishlistToReturn;
  }

  @override
  Future<WishlistModel> addWishlistItem(AddWishlistItemRequestModel request) async => wishlistToReturn;

  @override
  Future<WishlistModel> removeWishlistItem(String wishlistItemId) async {
    wishlistToReturn = WishlistModel(
      id: wishlistToReturn.id,
      customerId: wishlistToReturn.customerId,
      itemCount: wishlistToReturn.items.where((i) => i.id != wishlistItemId).length,
      items: wishlistToReturn.items.where((i) => i.id != wishlistItemId).toList(),
    );
    return wishlistToReturn;
  }

  @override
  Future<WishlistModel> clearWishlist() async {
    wishlistToReturn = WishlistModel(
      id: wishlistToReturn.id,
      customerId: wishlistToReturn.customerId,
      itemCount: 0,
      items: const [],
    );
    return wishlistToReturn;
  }
}

void main() {
  testWidgets('WishlistScreen renders empty state when no items exist', (tester) async {
    final repo = _FakeWishlistRepository(
      wishlistToReturn: const WishlistModel(id: 'w1', customerId: 'c1', itemCount: 0, items: []),
    );
    final cubit = WishlistCubit(repository: repo);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const WishlistScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your wishlist is empty'), findsOneWidget);
    expect(find.text('Browse Products'), findsOneWidget);
  });

  testWidgets('WishlistScreen renders error state and retries', (tester) async {
    final repo = _FakeWishlistRepository(
      wishlistToReturn: const WishlistModel(id: 'w1', customerId: 'c1', itemCount: 0, items: []),
      shouldThrow: true,
    );
    final cubit = WishlistCubit(repository: repo);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const WishlistScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('WishlistScreen displays items with Option B price and removes item', (tester) async {
    final repo = _FakeWishlistRepository(
      wishlistToReturn: const WishlistModel(
        id: 'w1',
        customerId: 'c1',
        itemCount: 1,
        items: [
          WishlistItemModel(
            id: 'wi1',
            productId: 'p1',
            variantId: 'v1',
            addedAtUtc: '2026-12-01T00:00:00Z',
            productName: 'Wovzo Headphones',
            variantName: 'Matte Black',
            price: 2499,
            compareAtPrice: 2999,
            isAvailable: true,
          ),
        ],
      ),
    );
    final cubit = WishlistCubit(repository: repo);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const WishlistScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Wovzo Headphones'), findsOneWidget);
    expect(find.text('₹2499.00'), findsOneWidget);
    expect(find.text('₹2999.00'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(find.text('Your wishlist is empty'), findsOneWidget);
  });
}
