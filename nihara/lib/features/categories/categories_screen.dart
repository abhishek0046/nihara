import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/nihara_app_bar.dart';
import '../../core/widgets/nihara_bottom_nav.dart';
import '../../core/widgets/nihara_image.dart';
import '../../core/widgets/product_card.dart';
import '../../providers/category_provider.dart';
import '../../providers/product_provider.dart';
import '../../models/category_model.dart';

// ── Categories Grid Screen ─────────────────────────────────────

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const NiharaAppBar(title: 'Categories'),
      body: categories.when(
        data: (list) => list.isEmpty
            ? _EmptyState()
            : _CategoryGrid(categories: list),
        loading: () => _CategoryGridSkeleton(),
        error: (e, _) => _ErrorState(message: e.toString()),
      ),
      bottomNavigationBar: const NiharaBottomNav(currentIndex: 1),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.categories});

  final List<CategoryModel> categories;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.85,
      ),
      itemCount: categories.length,
      itemBuilder: (_, i) => _CategoryTile(category: categories[i]),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category});

  final CategoryModel category;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/categories/${category.id}'),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          color: AppColors.surface,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (category.imageUrl != null)
              NiharaImage(url: category.imageUrl!, fit: BoxFit.cover)
            else
              Container(
                color: AppColors.blushRoseLight,
                child: const Icon(
                  Icons.category_outlined,
                  size: 48,
                  color: AppColors.blushRose,
                ),
              ),

            // Bottom gradient + label
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.5, 1.0],
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.65),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 14,
              child: Text(
                category.name,
                style: AppTypography.headingSmall.copyWith(
                  color: Colors.white,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryGridSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.85,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => const NiharaShimmerBox(
        width: double.infinity,
        height: 200,
      ),
    );
  }
}

// ── Category Products Screen ───────────────────────────────────

class CategoryProductsScreen extends ConsumerStatefulWidget {
  const CategoryProductsScreen({
    super.key,
    required this.categoryId,
  });

  final String categoryId;

  @override
  ConsumerState<CategoryProductsScreen> createState() =>
      _CategoryProductsScreenState();
}

class _CategoryProductsScreenState
    extends ConsumerState<CategoryProductsScreen> {
  String _sortBy = 'newest'; // newest | price_asc | price_desc

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final products =
        ref.watch(productsByCategoryProvider(widget.categoryId));

    final categoryName = categories.maybeWhen(
      data: (list) {
        try {
          return list.firstWhere((c) => c.id == widget.categoryId).name;
        } catch (_) {
          return 'Products';
        }
      },
      orElse: () => 'Products',
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: NiharaAppBar(title: categoryName),
      body: Column(
        children: [
          // Sort bar
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(
                bottom: BorderSide(color: AppColors.divider),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.sort_rounded, size: 18,
                    color: AppColors.textSecondary),
                const SizedBox(width: 6),
                Text('Sort by:', style: AppTypography.bodySmall),
                const SizedBox(width: 8),
                _SortChip(
                  label: 'Newest',
                  selected: _sortBy == 'newest',
                  onTap: () => setState(() => _sortBy = 'newest'),
                ),
                const SizedBox(width: 8),
                _SortChip(
                  label: '↑ Price',
                  selected: _sortBy == 'price_asc',
                  onTap: () => setState(() => _sortBy = 'price_asc'),
                ),
                const SizedBox(width: 8),
                _SortChip(
                  label: '↓ Price',
                  selected: _sortBy == 'price_desc',
                  onTap: () => setState(() => _sortBy = 'price_desc'),
                ),
              ],
            ),
          ),

          // Product grid
          Expanded(
            child: products.when(
              data: (list) {
                final sorted = [...list];
                if (_sortBy == 'price_asc') {
                  sorted.sort((a, b) => a.basePrice.compareTo(b.basePrice));
                } else if (_sortBy == 'price_desc') {
                  sorted.sort((a, b) => b.basePrice.compareTo(a.basePrice));
                }

                if (sorted.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.inventory_2_outlined,
                            size: 56, color: AppColors.textTertiary),
                        const SizedBox(height: 16),
                        Text(
                          'No products in this category yet',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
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
                  itemCount: sorted.length,
                  itemBuilder: (_, i) => ProductCard(product: sorted[i]),
                );
              },
              loading: () => GridView.builder(
                padding: const EdgeInsets.all(AppSpacing.md),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 0.6,
                ),
                itemCount: 6,
                itemBuilder: (_, __) => const ProductCardSkeleton(width: 200),
              ),
              error: (e, _) => Center(
                child: Text('Error: $e',
                    style: AppTypography.bodyMedium),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  const _SortChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppSpacing.animFast,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? AppColors.textPrimary : AppColors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.textPrimary : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: selected ? Colors.white : AppColors.textSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.grid_view_outlined, size: 64, color: AppColors.textTertiary),
          const SizedBox(height: 16),
          Text(
            'Categories coming soon',
            style: AppTypography.headingSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Something went wrong',
        style: AppTypography.bodyMedium.copyWith(color: AppColors.error),
      ),
    );
  }
}
