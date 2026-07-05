import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/product_provider.dart';

class AdminProductsScreen extends ConsumerWidget {
  const AdminProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Open Add Product Dialog
        },
        backgroundColor: AppColors.textPrimary,
        child: const Icon(Icons.add, color: AppColors.surface),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Products Inventory', style: AppTypography.headingLarge),
            const SizedBox(height: AppSpacing.md),
            Text('Add, edit, or remove products from the store.', style: AppTypography.bodyMedium),
            const SizedBox(height: AppSpacing.xl),
            
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.divider),
                ),
                child: productsAsync.when(
                  data: (products) {
                    if (products.isEmpty) {
                      return const Center(child: Text('No products found.'));
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: products.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return ListTile(
                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: AppColors.divider,
                              borderRadius: BorderRadius.circular(4),
                              image: product.primaryImageUrl.isNotEmpty 
                                ? DecorationImage(image: NetworkImage(product.primaryImageUrl), fit: BoxFit.cover)
                                : null,
                            ),
                          ),
                          title: Text(product.name, style: AppTypography.headingSmall),
                          subtitle: Text('₹${product.basePrice.toStringAsFixed(2)} • Stock: ${product.variants.fold<int>(0, (sum, v) => sum + v.stockQuantity)}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, color: AppColors.textSecondary),
                                onPressed: () {
                                  // Edit product
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                onPressed: () {
                                  // Delete product
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('Error loading products: $err')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
