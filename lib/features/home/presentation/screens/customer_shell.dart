import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../cart/presentation/bloc/cart_cubit.dart';

class CustomerShell extends StatelessWidget {
  final Widget child;

  const CustomerShell({super.key, required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    String location = '/home';
    try {
      location = GoRouterState.of(context).uri.path;
    } catch (_) {
      // Fallback if not inside a GoRouter (e.g. In isolated widget tests)
    }

    if (location.startsWith('/categories')) {
      return 1;
    }
    if (location.startsWith('/cart')) {
      return 2;
    }
    if (location.startsWith('/orders')) {
      return 3;
    }
    if (location.startsWith('/profile')) {
      return 4;
    }
    // Default to Home
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/categories');
        break;
      case 2:
        context.go('/cart');
        break;
      case 3:
        context.go('/orders');
        break;
      case 4:
        context.go('/profile');
        break;
    }
  }

  Widget _buildCartIcon({required bool isActive}) {
    final icon = Icon(isActive ? Icons.shopping_bag : Icons.shopping_bag_outlined);
    return Builder(
      builder: (context) {
        try {
          final cubit = context.watch<CartCubit?>();
          final count = cubit?.state.itemCount ?? 0;
          if (count > 0) {
            return Badge(
              label: Text('$count'),
              child: icon,
            );
          }
        } catch (_) {
          // If CartCubit is not provided in context (e.g. In isolated router tests), fallback cleanly to standard icon
        }
        return icon;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _calculateSelectedIndex(context),
        onTap: (index) => _onItemTapped(index, context),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF2563EB),
        unselectedItemColor: Colors.grey.shade600,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.category_outlined),
            activeIcon: Icon(Icons.category),
            label: 'Categories',
          ),
          BottomNavigationBarItem(
            icon: _buildCartIcon(isActive: false),
            activeIcon: _buildCartIcon(isActive: true),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
