import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../merchant_notifications/presentation/bloc/merchant_notifications_cubit.dart';
import '../../../merchant_banners/presentation/bloc/merchant_banners_cubit.dart';
import '../../../merchant_promotions/presentation/bloc/merchant_promotions_cubit.dart';
import '../../../merchant_reviews/presentation/bloc/merchant_reviews_cubit.dart';
import '../../../merchant_support/presentation/bloc/merchant_support_list_cubit.dart';
import '../../../store_context/presentation/bloc/store_context_cubit.dart';
import '../../../store_context/presentation/bloc/store_context_state.dart';

class MerchantShell extends StatefulWidget {
  final Widget child;

  const MerchantShell({super.key, required this.child});

  @override
  State<MerchantShell> createState() => _MerchantShellState();
}

class _MerchantShellState extends State<MerchantShell> {
  StreamSubscription<AuthState>? _authSub;
  StreamSubscription<StoreContextState>? _storeSub;

  @override
  void initState() {
    super.initState();
    _syncNotificationsContext();

    if (sl.isRegistered<AuthCubit>()) {
      _authSub = sl<AuthCubit>().stream.listen((_) => _syncNotificationsContext());
    }
    if (sl.isRegistered<StoreContextCubit>()) {
      _storeSub = sl<StoreContextCubit>().stream.listen((_) => _syncNotificationsContext());
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _storeSub?.cancel();
    super.dispose();
  }

  void _syncNotificationsContext() {
    final authState = sl.isRegistered<AuthCubit>() ? sl<AuthCubit>().state : null;
    final storeState =
        sl.isRegistered<StoreContextCubit>() ? sl<StoreContextCubit>().state : null;
    final isAuth =
        authState != null && authState.isAuthenticated && authState.user != null;
    final userId = isAuth ? authState.user!.userId : null;
    final storeId =
        storeState is StoreContextLoaded ? storeState.activeStoreId : null;

    if (sl.isRegistered<MerchantNotificationsCubit>()) {
      final notificationsCubit = sl<MerchantNotificationsCubit>();
      if (!isAuth) {
        notificationsCubit.clear();
      } else {
        notificationsCubit.syncContext(userId: userId, storeId: storeId);
      }
    }

    if (sl.isRegistered<MerchantSupportListCubit>()) {
      final supportCubit = sl<MerchantSupportListCubit>();
      if (!isAuth) {
        supportCubit.clear();
      } else {
        supportCubit.syncContext(userId: userId, storeId: storeId);
      }
    }

    if (sl.isRegistered<MerchantPromotionsCubit>()) {
      final promotionsCubit = sl<MerchantPromotionsCubit>();
      if (!isAuth) {
        promotionsCubit.clear();
      } else {
        promotionsCubit.syncContext(userId: userId, storeId: storeId);
      }
    }

    if (sl.isRegistered<MerchantReviewsCubit>()) {
      final reviewsCubit = sl<MerchantReviewsCubit>();
      if (!isAuth) {
        reviewsCubit.clear();
      } else {
        reviewsCubit.syncContext(userId: userId, storeId: storeId);
      }
    }

    if (sl.isRegistered<MerchantBannersCubit>()) {
      final bannersCubit = sl<MerchantBannersCubit>();
      if (!isAuth) {
        bannersCubit.clear();
      } else {
        bannersCubit.syncContext(userId: userId, storeId: storeId);
      }
    }
  }

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/business/pos')) {
      return 1;
    }
    if (location.startsWith('/business/orders')) {
      return 2;
    }
    if (location.startsWith('/business/products')) {
      return 3;
    }
    if (location.startsWith('/business/settings') || location.startsWith('/business/staff')) {
      return 4;
    }
    // Default to Home
    return 0; 
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/business/dashboard');
        break;
      case 1:
        context.go('/business/pos');
        break;
      case 2:
        context.go('/business/orders');
        break;
      case 3:
        context.go('/business/products');
        break;
      case 4:
        context.go('/business/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scaffold = Scaffold(
      body: widget.child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _calculateSelectedIndex(context),
        onTap: (index) => _onItemTapped(index, context),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Invoice',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt_outlined),
            activeIcon: Icon(Icons.list_alt),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            activeIcon: Icon(Icons.inventory_2),
            label: 'Catalogue',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Manage',
          ),
        ],
      ),
    );

    if (sl.isRegistered<MerchantNotificationsCubit>()) {
      return BlocProvider<MerchantNotificationsCubit>.value(
        value: sl<MerchantNotificationsCubit>(),
        child: scaffold,
      );
    }
    return scaffold;
  }
}
