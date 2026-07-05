import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/order_provider.dart';

class AdminOrdersScreen extends ConsumerWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // For admin, we should technically fetch all orders, but for now we'll use the existing provider
    // In a real app, you'd have an admin-specific provider that fetches all orders.
    final ordersAsync = ref.watch(userOrdersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Orders Management', style: AppTypography.headingLarge),
            const SizedBox(height: AppSpacing.md),
            Text('Manage and update order statuses here.', style: AppTypography.bodyMedium),
            const SizedBox(height: AppSpacing.xl),
            
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.divider),
                ),
                child: ordersAsync.when(
                  data: (orders) {
                    if (orders.isEmpty) {
                      return const Center(child: Text('No orders found in the system.'));
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: orders.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        return ListTile(
                          title: Text('Order #${order.id.substring(0, 8).toUpperCase()}', style: AppTypography.headingSmall),
                          subtitle: Text('Status: ${order.status.toUpperCase()} • Total: ₹${order.total.toStringAsFixed(2)}'),
                          trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                          onTap: () {
                            // TODO: Open order details dialog or screen to change status
                          },
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('Error loading orders: $err')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
