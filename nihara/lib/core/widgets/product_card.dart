import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../../providers/cart_wishlist_provider.dart';
import '../../models/product_model.dart';
import 'nihara_image.dart';

/// Product card — used in grids and horizontal scrolls.
/// Shows image, name, price, wishlist toggle, and discount badge.
class ProductCard extends ConsumerWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.width,
    this.imageHeight = 220,
  });

  final ProductModel product;
  final double? width;
  final double imageHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlist = ref.watch(wishlistProvider);
    final isWishlisted = wishlist.valueOrNull?.contains(product.id) ?? false;

    return GestureDetector(
      onTap: () => context.push('/product/${product.id}'),
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(
            color: AppColors.divider.withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Product Image ───────────────────────────
            Stack(
              children: [
                NiharaImage(
                  url: product.primaryImageUrl,
                  height: imageHeight,
                  width: width ?? double.infinity,
                  fit: BoxFit.cover,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppSpacing.cardRadius),
                  ),
                ),

                // Discount badge
                if (product.hasDiscount)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.goldAccent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${product.discountPercent.toInt()}% OFF',
                        style: AppTypography.labelSmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 9,
                        ),
                      ),
                    ),
                  ),

                // Wishlist button
                Positioned(
                  top: 8,
                  right: 8,
                  child: _WishlistButton(
                    productId: product.id,
                    isWishlisted: isWishlisted,
                    onToggle: () =>
                        ref.read(wishlistProvider.notifier).toggle(product.id),
                  ),
                ),

                // Out of stock overlay
                if (!product.isAvailable)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppSpacing.cardRadius),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.textPrimary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'OUT OF STOCK',
                          style: AppTypography.labelSmall.copyWith(
                            color: Colors.white,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            // ── Product Info ────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: AppTypography.labelLarge.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '₹${product.basePrice.toStringAsFixed(0)}',
                        style: AppTypography.headingSmall.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (product.hasDiscount) ...[
                        const SizedBox(width: 6),
                        Text(
                          '₹${product.compareAtPrice!.toStringAsFixed(0)}',
                          style: AppTypography.priceStrikethrough,
                        ),
                      ],
                    ],
                  ),

                  // Dynamic Delivery Tag (Day 4/5 Code Challenge)
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.local_shipping_outlined,
                        size: 12,
                        color: product.basePrice >= 999.0
                            ? Colors.green.shade700
                            : AppColors.textTertiary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        product.basePrice >= 999.0
                            ? 'FREE DELIVERY'
                            : 'STANDARD DELIVERY',
                        style: AppTypography.labelSmall.copyWith(
                          fontSize: 9,
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.bold,
                          color: product.basePrice >= 999.0
                              ? Colors.green.shade700
                              : AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),

                  // Rating
                  if (product.averageRating != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 12,
                          color: AppColors.goldAccent,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          product.averageRating!.toStringAsFixed(1),
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        if (product.reviewCount != null) ...[
                          Text(
                            ' (${product.reviewCount})',
                            style: AppTypography.labelSmall,
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WishlistButton extends StatefulWidget {
  const _WishlistButton({
    required this.productId,
    required this.isWishlisted,
    required this.onToggle,
  });

  final String productId;
  final bool isWishlisted;
  final VoidCallback onToggle;

  @override
  State<_WishlistButton> createState() => _WishlistButtonState();
}

class _WishlistButtonState extends State<_WishlistButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0), weight: 50),
    ]).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _handleTap() {
    _ctrl.forward(from: 0);
    widget.onToggle();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
              ),
            ],
          ),
          child: Icon(
            widget.isWishlisted
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            size: 16,
            color: widget.isWishlisted
                ? AppColors.error
                : AppColors.textTertiary,
          ),
        ),
      ),
    );
  }
}

/// Horizontal shimmer skeleton for product rows.
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key, this.width = 160});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NiharaShimmerBox(
            width: width,
            height: 200,
            borderRadius: AppSpacing.cardRadius,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NiharaShimmerBox(width: width * 0.7, height: 14),
                const SizedBox(height: 6),
                NiharaShimmerBox(width: width * 0.4, height: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
