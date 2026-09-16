import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MerchantShell extends StatelessWidget {
  final Widget child;

  const MerchantShell({super.key, required this.child});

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
    return Scaffold(
      body: child,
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
  }
}
