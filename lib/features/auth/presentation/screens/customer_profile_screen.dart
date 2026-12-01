import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/auth_cubit.dart';
import '../bloc/auth_state.dart';
import '../../../store_context/presentation/bloc/store_context_cubit.dart';
import '../../../store_context/presentation/bloc/store_context_state.dart';

class CustomerProfileScreen extends StatelessWidget {
  const CustomerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
      ),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          final user = authState.user;
          final phone = user?.phoneNumber ?? user?.email ?? 'Customer';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // User Info Card
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 30,
                          backgroundColor: Color(0xFF2563EB),
                          child: Icon(Icons.person, size: 36, color: Colors.white),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                phone,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'Customer Account',
                                  style: TextStyle(color: Colors.green.shade700, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Active Store Card
                BlocBuilder<StoreContextCubit, StoreContextState>(
                  builder: (context, storeState) {
                    final storeName = storeState is StoreContextLoaded ? (storeState.activeStore?.name ?? 'Selected Store') : 'Selected Store';
                    return Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: const Icon(Icons.storefront, color: Color(0xFF2563EB)),
                        title: const Text('Shopping At', style: TextStyle(fontSize: 13, color: Colors.grey)),
                        subtitle: Text(storeName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        trailing: OutlinedButton(
                          onPressed: () => context.push('/store-discovery'),
                          child: const Text('Change'),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Navigation Options
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.receipt_long_outlined, color: Colors.blue),
                        title: const Text('My Orders'),
                        subtitle: const Text('View and track your orders'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/orders'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.shopping_bag_outlined, color: Colors.orange),
                        title: const Text('Shopping Cart'),
                        subtitle: const Text('Items saved for purchase'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/cart'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.favorite_outline, color: Colors.red),
                        title: const Text('My Wishlist'),
                        subtitle: const Text('Saved products for later'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/wishlist'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.location_on_outlined, color: Colors.green),
                        title: const Text('Saved Addresses'),
                        subtitle: const Text('Manage delivery addresses'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/addresses'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.notifications_outlined, color: Colors.purple),
                        title: const Text('Notifications'),
                        subtitle: const Text('Order updates and alerts'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/notifications'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.support_agent_outlined, color: Colors.teal),
                        title: const Text('Support Centre'),
                        subtitle: const Text('View or create support tickets'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/support'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Logout Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (dCtx) => AlertDialog(
                          title: const Text('Sign Out'),
                          content: const Text('Are you sure you want to sign out?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('Cancel')),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(dCtx);
                                context.read<AuthCubit>().logout();
                                context.go('/login');
                              },
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                              child: const Text('Sign Out', style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.logout, color: Colors.red),
                    label: const Text('Sign Out', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
