import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/nihara_app_bar.dart';
import '../../core/widgets/nihara_button.dart';
import '../../core/widgets/nihara_image.dart';
import '../../providers/product_provider.dart';
import '../../providers/cart_wishlist_provider.dart';
import '../../models/product_model.dart';
import '../../models/cart_item_model.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _imageIndex = 0;
  String? _selectedColorName;
  String? _selectedSize;
  final _pageCtrl = PageController();

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  void _selectColor(String colorName) {
    setState(() {
      _selectedColorName = colorName;
      _selectedSize = null; // reset size when color changes
    });
  }

  void _selectSize(String size) {
    setState(() => _selectedSize = size);
  }

  ProductVariantModel? get _selectedVariant {
    if (_selectedColorName == null || _selectedSize == null) return null;
    final product = ref.read(productByIdProvider(widget.productId)).valueOrNull;
    if (product == null) return null;
    try {
      return product.variants.firstWhere(
        (v) => v.colorName == _selectedColorName && v.size == _selectedSize,
      );
    } catch (_) {
      return null;
    }
  }

  void _addToCart(ProductModel product) {
    final variant = _selectedVariant;
    if (variant == null) {
      _showSnack('Please select a color and size');
      return;
    }

    ref.read(cartProvider.notifier).addItem(
          CartItemModel(
            productId: product.id,
            variantId: variant.id,
            productName: product.name,
            colorName: variant.colorName,
            colorHex: variant.colorHex,
            size: variant.size,
            imageUrl: variant.variantImageUrl ?? product.primaryImageUrl,
            unitPrice: product.basePrice,
            quantity: 1,
          ),
        );
    _showSnack('Added to cart!');
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message,
            style: AppTypography.bodySmall.copyWith(color: Colors.white)),
        backgroundColor: AppColors.textPrimary,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(AppSpacing.md),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productByIdProvider(widget.productId));
    final wishlist = ref.watch(wishlistProvider);

    return productAsync.when(
      data: (product) {
        if (product == null) {
          return Scaffold(
            appBar: const NiharaAppBar(),
            body: const Center(child: Text('Product not found')),
          );
        }
        return _buildDetail(product, wishlist);
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Scaffold(
        appBar: const NiharaAppBar(),
        body: const Center(child: Text('Failed to load product')),
      ),
    );
  }

  Widget _buildDetail(ProductModel product, AsyncValue<Set<String>> wishlist) {
    final isWishlisted = wishlist.valueOrNull?.contains(product.id) ?? false;
    final images = product.images;

    // Available sizes for selected color (or all if no color selected)
    final sizesForColor = _selectedColorName == null
        ? <String>[]
        : product.variants
            .where((v) => v.colorName == _selectedColorName)
            .map((v) => v.size)
            .toList();

    // Unique color options
    final colors = product.availableColors;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Image Carousel ──────────────────────────
          SliverAppBar(
            pinned: false,
            floating: false,
            automaticallyImplyLeading: false,
            backgroundColor: AppColors.background,
            expandedHeight: 420,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  // Image pages
                  PageView.builder(
                    controller: _pageCtrl,
                    onPageChanged: (i) => setState(() => _imageIndex = i),
                    itemCount: images.isEmpty ? 1 : images.length,
                    itemBuilder: (_, i) => images.isEmpty
                        ? Container(
                            color: AppColors.blushRoseLight,
                            child: const Icon(
                              Icons.image_not_supported_outlined,
                              size: 80,
                              color: AppColors.blushRose,
                            ),
                          )
                        : NiharaImage(
                            url: images[i].imageUrl, fit: BoxFit.cover),
                  ),

                  // Back button
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 8,
                    left: 8,
                    child: GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 16,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),

                  // Wishlist
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 8,
                    right: 12,
                    child: GestureDetector(
                      onTap: () => ref
                          .read(wishlistProvider.notifier)
                          .toggle(product.id),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Icon(
                          isWishlisted
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 18,
                          color: isWishlisted
                              ? AppColors.error
                              : AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ),

                  // Discount badge
                  if (product.hasDiscount)
                    Positioned(
                      bottom: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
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
                          ),
                        ),
                      ),
                    ),

                  // Image indicators
                  if (images.length > 1)
                    Positioned(
                      bottom: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black45,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_imageIndex + 1}/${images.length}',
                          style: AppTypography.labelSmall.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ── Product Info ────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + Rating
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          style: AppTypography.displaySmall,
                        ),
                      ),
                      if (product.averageRating != null) ...[
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.star_rounded,
                                    size: 16, color: AppColors.goldAccent),
                                const SizedBox(width: 2),
                                Text(
                                  product.averageRating!.toStringAsFixed(1),
                                  style: AppTypography.headingSmall,
                                ),
                              ],
                            ),
                            Text(
                              '${product.reviewCount} reviews',
                              style: AppTypography.labelSmall,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Price
                  Row(
                    children: [
                      Text(
                        '₹${product.basePrice.toStringAsFixed(0)}',
                        style: AppTypography.priceLarge,
                      ),
                      if (product.hasDiscount) ...[
                        const SizedBox(width: 10),
                        Text(
                          '₹${product.compareAtPrice!.toStringAsFixed(0)}',
                          style: AppTypography.priceStrikethrough,
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'You save ₹${(product.compareAtPrice! - product.basePrice).toStringAsFixed(0)}',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),

                  // Stock indicator
                  const SizedBox(height: 8),
                  _StockBadge(isAvailable: product.isAvailable),

                  const Divider(height: 32, color: AppColors.divider),

                  // Color selector
                  if (colors.isNotEmpty) ...[
                    Text('Color', style: AppTypography.labelLarge),
                    const SizedBox(height: 10),
                    _ColorSelector(
                      variants: colors,
                      selected: _selectedColorName,
                      onSelect: _selectColor,
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Size selector
                  if (_selectedColorName != null &&
                      sizesForColor.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Size', style: AppTypography.labelLarge),
                        GestureDetector(
                          onTap: () => _showSizeGuide(context),
                          child: Text(
                            'Size Guide',
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.textPrimary,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _SizeSelector(
                      sizes: sizesForColor,
                      selected: _selectedSize,
                      availableVariants: product.variants,
                      selectedColor: _selectedColorName!,
                      onSelect: _selectSize,
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Description
                  if (product.description != null &&
                      product.description!.isNotEmpty) ...[
                    Text('Description', style: AppTypography.labelLarge),
                    const SizedBox(height: 8),
                    Text(
                      product.description!,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.7,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],

                  // Tags
                  if (product.tags.isNotEmpty) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: product.tags
                          .map(
                            (tag) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.blushRoseLight,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '#$tag',
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],

                  // Add to Cart button
                  NiharaButton(
                    label: 'ADD TO CART',
                    onPressed:
                        product.isAvailable ? () => _addToCart(product) : null,
                    isFullWidth: true,
                  ),

                  SizedBox(
                      height: AppSpacing.xl +
                          MediaQuery.of(context).padding.bottom),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSizeGuide(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Size Guide', style: AppTypography.headingMedium),
            const SizedBox(height: AppSpacing.md),
            _sizeRow('XS', '32–34'),
            _sizeRow('S', '34–36'),
            _sizeRow('M', '36–38'),
            _sizeRow('L', '38–40'),
            _sizeRow('XL', '40–42'),
            _sizeRow('XXL', '42–44'),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  Widget _sizeRow(String size, String bust) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Text(size, style: AppTypography.labelLarge),
          ),
          Text('Bust: $bust"', style: AppTypography.bodyMedium),
        ],
      ),
    );
  }
}

class _StockBadge extends StatelessWidget {
  const _StockBadge({required this.isAvailable});

  final bool isAvailable;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: isAvailable ? AppColors.success : AppColors.error,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          isAvailable ? 'In Stock' : 'Out of Stock',
          style: AppTypography.labelMedium.copyWith(
            color: isAvailable ? AppColors.success : AppColors.error,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ColorSelector extends StatelessWidget {
  const _ColorSelector({
    required this.variants,
    required this.selected,
    required this.onSelect,
  });

  final List<ProductVariantModel> variants;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: variants.map((v) {
        final isSelected = selected == v.colorName;
        // Parse hex color
        Color swatchColor = AppColors.blushRose;
        try {
          final hex = v.colorHex.replaceAll('#', '');
          swatchColor = Color(int.parse('FF$hex', radix: 16));
        } catch (_) {}

        return GestureDetector(
          onTap: () => onSelect(v.colorName),
          child: Tooltip(
            message: v.colorName,
            child: AnimatedContainer(
              duration: AppSpacing.animFast,
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: swatchColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color:
                      isSelected ? AppColors.textPrimary : Colors.transparent,
                  width: 2.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: swatchColor.withValues(alpha: 0.4),
                          blurRadius: 8,
                          spreadRadius: 2,
                        )
                      ]
                    : null,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _SizeSelector extends StatelessWidget {
  const _SizeSelector({
    required this.sizes,
    required this.selected,
    required this.availableVariants,
    required this.selectedColor,
    required this.onSelect,
  });

  final List<String> sizes;
  final String? selected;
  final List<ProductVariantModel> availableVariants;
  final String selectedColor;
  final ValueChanged<String> onSelect;

  bool _isAvailable(String size) {
    try {
      final v = availableVariants.firstWhere(
        (v) => v.colorName == selectedColor && v.size == size,
      );
      return v.inStock;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: sizes.map((size) {
        final available = _isAvailable(size);
        final isSelected = selected == size;

        return GestureDetector(
          onTap: available ? () => onSelect(size) : null,
          child: AnimatedContainer(
            duration: AppSpacing.animFast,
            width: 52,
            height: 40,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.textPrimary : AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected
                    ? AppColors.textPrimary
                    : available
                        ? AppColors.divider
                        : AppColors.divider.withValues(alpha: 0.4),
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  size,
                  style: AppTypography.labelMedium.copyWith(
                    color: isSelected
                        ? Colors.white
                        : available
                            ? AppColors.textPrimary
                            : AppColors.textTertiary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (!available)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _CrossOutPainter(),
                    ),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _CrossOutPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textTertiary.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    canvas.drawLine(const Offset(0, 0), Offset(size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(_) => false;
}
