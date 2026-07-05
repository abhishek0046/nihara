import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/nihara_app_bar.dart';
import '../../core/widgets/nihara_bottom_nav.dart';
import '../../core/widgets/nihara_image.dart';
import '../../providers/cart_wishlist_provider.dart';
import '../../models/cart_item_model.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final subtotal = ref.watch(cartSubtotalProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const NiharaAppBar(title: 'Cart', showSearch: false),
      body: cart.isEmpty
          ? _EmptyCart()
          : Column(
              children: [
                // Items list
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: cart.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (_, i) => _CartItemTile(item: cart[i]),
                  ),
                ),

                // Summary + Checkout
                _CartSummary(
                  subtotal: subtotal,
                  onCheckout: () => context.push('/checkout'),
                ),
              ],
            ),
      bottomNavigationBar: const NiharaBottomNav(currentIndex: 3),
    );
  }
}

class _CartItemTile extends ConsumerWidget {
  const _CartItemTile({required this.item});

  final CartItemModel item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartNotifier = ref.read(cartProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Row(
        children: [
          // Image
          NiharaImage(
            url: item.imageUrl,
            width: 90,
            height: 110,
            fit: BoxFit.cover,
            borderRadius: BorderRadius.circular(10),
          ),

          const SizedBox(width: AppSpacing.sm),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: AppTypography.labelLarge,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    // Color swatch
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: _hexColor(item.colorHex),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.divider),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${item.colorName} · ${item.size}',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '₹${item.unitPrice.toStringAsFixed(0)}',
                  style: AppTypography.headingSmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),

                // Qty stepper + remove
                Row(
                  children: [
                    _QtyButton(
                      icon: Icons.remove,
                      onTap: () => cartNotifier.updateQuantity(
                        item.key,
                        item.quantity - 1,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '${item.quantity}',
                        style: AppTypography.headingSmall,
                      ),
                    ),
                    _QtyButton(
                      icon: Icons.add,
                      onTap: () => cartNotifier.updateQuantity(
                        item.key,
                        item.quantity + 1,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => cartNotifier.removeItem(item.key),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        size: 20,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _hexColor(String hex) {
    try {
      return Color(int.parse('FF${hex.replaceAll('#', '')}', radix: 16));
    } catch (_) {
      return AppColors.blushRose;
    }
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.divider),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: AppColors.textPrimary),
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  const _CartSummary({
    required this.subtotal,
    required this.onCheckout,
  });

  final double subtotal;
  final VoidCallback onCheckout;

  static const _deliveryFee = 99.0;
  static const _freeShippingThreshold = 999.0;

  @override
  Widget build(BuildContext context) {
    final isFreeShipping = subtotal >= _freeShippingThreshold;
    final total = subtotal + (isFreeShipping ? 0 : _deliveryFee);

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xl,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Column(
        children: [
          _SummaryRow('Subtotal', '₹${subtotal.toStringAsFixed(0)}'),
          const SizedBox(height: 6),
          _SummaryRow(
            'Delivery',
            isFreeShipping ? 'FREE' : '₹${_deliveryFee.toStringAsFixed(0)}',
            valueColor:
                isFreeShipping ? AppColors.success : AppColors.textPrimary,
          ),
          if (!isFreeShipping) ...[
            const SizedBox(height: 4),
            Text(
              'Add ₹${(_freeShippingThreshold - subtotal).toStringAsFixed(0)} more for free shipping',
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const Divider(height: 20, color: AppColors.divider),
          _SummaryRow(
            'Total',
            '₹${total.toStringAsFixed(0)}',
            isBold: true,
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            height: AppSpacing.buttonHeight,
            child: ElevatedButton(
              onPressed: onCheckout,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.textPrimary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppSpacing.buttonRadius),
                ),
                elevation: 0,
              ),
              child: Text(
                'PROCEED TO CHECKOUT',
                style: AppTypography.button.copyWith(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(
    this.label,
    this.value, {
    this.isBold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final style = isBold ? AppTypography.headingSmall : AppTypography.bodyMedium;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(
          value,
          style: style.copyWith(color: valueColor),
        ),
      ],
    );
  }
}

class _EmptyCart extends StatelessWidget {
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
              color: AppColors.goldAccentLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 40,
              color: AppColors.goldAccent,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Your cart is empty', style: AppTypography.headingSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Add items to your cart to checkout',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
