import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/nihara_app_bar.dart';
import '../../core/widgets/nihara_bottom_nav.dart';
import '../../core/widgets/product_card.dart';
import '../../providers/cart_wishlist_provider.dart';
import '../../providers/product_provider.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistAsync = ref.watch(wishlistProvider);
    final productsAsync = ref.watch(productsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const NiharaAppBar(title: 'Wishlist', showSearch: false),
      body: wishlistAsync.when(
        data: (wishlistIds) {
          return productsAsync.when(
            data: (allProducts) {
              final wishlisted = allProducts
                  .where((p) => wishlistIds.contains(p.id))
                  .toList();

              if (wishlisted.isEmpty) {
                return _EmptyWishlist();
              }

              return GridView.builder(
                padding: const EdgeInsets.all(AppSpacing.md),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 0.6,
                ),
                itemCount: wishlisted.length,
                itemBuilder: (_, i) => ProductCard(product: wishlisted[i]),
              );
            },
            loading: () => _WishlistSkeleton(),
            error: (_, __) => const Center(
                child: Text('Failed to load products')),
          );
        },
        loading: () => _WishlistSkeleton(),
        error: (_, __) => const Center(
            child: Text('Failed to load wishlist')),
      ),
      bottomNavigationBar: const NiharaBottomNav(currentIndex: 2),
    );
  }
}

class _EmptyWishlist extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: AppColors.blushRoseLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_border_rounded,
              size: 40,
              color: AppColors.blushRose,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Your wishlist is empty',
            style: AppTypography.headingSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Tap the heart icon on any product\nto save it here',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _WishlistSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.6,
      ),
      itemCount: 4,
      itemBuilder: (_, __) => const ProductCardSkeleton(width: 200),
    );
  }
}
