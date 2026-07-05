import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/nihara_app_bar.dart';
import '../../core/widgets/nihara_bottom_nav.dart';
import '../../core/widgets/nihara_image.dart';
import '../../core/widgets/product_card.dart';
import '../../providers/banner_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/product_provider.dart';
import '../../models/banner_model.dart';
import '../../models/category_model.dart';
import '../../models/product_model.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _bannerPage = PageController();
  int _bannerIndex = 0;

  @override
  void dispose() {
    _bannerPage.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banners = ref.watch(bannersProvider);
    final categories = ref.watch(categoriesProvider);
    final newArrivals = ref.watch(newArrivalsProvider);
    final allProducts = ref.watch(productsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const NiharaAppBar(showSearch: true),
      body: RefreshIndicator(
        color: AppColors.textPrimary,
        onRefresh: () async {
          ref.invalidate(bannersProvider);
          ref.invalidate(categoriesProvider);
          ref.invalidate(newArrivalsProvider);
          ref.invalidate(productsProvider);
        },
        child: CustomScrollView(
          slivers: [
            // ── Hero Banner ─────────────────────────────
            SliverToBoxAdapter(
              child: banners.when(
                data: (list) => list.isEmpty
                    ? _EmptyBannerPlaceholder()
                    : _BannerCarousel(
                        banners: list,
                        controller: _bannerPage,
                        currentIndex: _bannerIndex,
                        onPageChanged: (i) =>
                            setState(() => _bannerIndex = i),
                      ),
                loading: () => const NiharaShimmerBox(
                  width: double.infinity,
                  height: 220,
                  borderRadius: 0,
                ),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ),

            // ── Category Strip ──────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, AppSpacing.lg, 0, 0,
                ),
                child: Text(
                  'Shop by Category',
                  style: AppTypography.headingMedium,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 110,
                child: categories.when(
                  data: (list) => _CategoryStrip(categories: list),
                  loading: () => ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    itemCount: 5,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppSpacing.md),
                    itemBuilder: (_, __) => Column(
                      children: [
                        const NiharaShimmerBox(
                            width: 64, height: 64, borderRadius: 32),
                        const SizedBox(height: 6),
                        NiharaShimmerBox(width: 48, height: 10),
                      ],
                    ),
                  ),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ),
            ),

            // ── Interactive Promo Banner (Day 5 Lesson) ─────
            SliverToBoxAdapter(
              child: _PromoBanner(),
            ),

            // ── New Arrivals ────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, AppSpacing.xl, AppSpacing.md, 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('New Arrivals', style: AppTypography.headingMedium),
                    GestureDetector(
                      onTap: () => context.push('/categories'),
                      child: Text(
                        'See all',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.textPrimary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 340,
                child: newArrivals.when(
                  data: (list) => list.isEmpty
                      ? const _EmptyProductsMessage()
                      : _HorizontalProductRow(products: list),
                  loading: () => _HorizontalProductRowSkeleton(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ),
            ),

            // ── Trending Section Title ───────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, AppSpacing.xl, AppSpacing.md, 0,
                ),
                child: Text('Trending Now', style: AppTypography.headingMedium),
              ),
            ),

            // ── Product Grid ─────────────────────────────
            allProducts.when(
              data: (list) {
                if (list.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: _EmptyProductsMessage(),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: AppSpacing.md,
                      crossAxisSpacing: AppSpacing.md,
                      childAspectRatio: 0.55,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => ProductCard(product: list[i]),
                      childCount: list.length,
                    ),
                  ),
                );
              },
              loading: () => SliverPadding(
                padding: const EdgeInsets.all(AppSpacing.md),
                sliver: SliverGrid(
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: AppSpacing.md,
                    crossAxisSpacing: AppSpacing.md,
                    childAspectRatio: 0.6,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, __) => const ProductCardSkeleton(width: 200),
                    childCount: 4,
                  ),
                ),
              ),
              error: (_, __) => const SliverToBoxAdapter(
                child: SizedBox.shrink(),
              ),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.xl),
            ),
          ],
        ),
      ),
      bottomNavigationBar:
          const NiharaBottomNav(currentIndex: 0),
    );
  }
}

// ── Banner Carousel ────────────────────────────────────────────

class _BannerCarousel extends StatefulWidget {
  const _BannerCarousel({
    required this.banners,
    required this.controller,
    required this.currentIndex,
    required this.onPageChanged,
  });

  final List<BannerModel> banners;
  final PageController controller;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;

  @override
  State<_BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<_BannerCarousel> {
  @override
  void initState() {
    super.initState();
    _startAutoPlay();
  }

  void _startAutoPlay() {
    Future.delayed(const Duration(seconds: 4), () {
      if (!mounted) return;
      if (widget.controller.hasClients) {
        final next = (widget.currentIndex + 1) % widget.banners.length;
        widget.controller.animateToPage(
          next,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      }
      _startAutoPlay();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        SizedBox(
          height: 220,
          child: PageView.builder(
            controller: widget.controller,
            onPageChanged: widget.onPageChanged,
            itemCount: widget.banners.length,
            itemBuilder: (_, i) {
              final banner = widget.banners[i];
              return Stack(
                fit: StackFit.expand,
                children: [
                  NiharaImage(url: banner.imageUrl, fit: BoxFit.cover),
                  // Gradient overlay for text legibility
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.45),
                        ],
                      ),
                    ),
                  ),
                  if (banner.title != null || banner.subtitle != null)
                    Positioned(
                      left: AppSpacing.md,
                      right: AppSpacing.md,
                      bottom: 32,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (banner.title != null)
                            Text(
                              banner.title!,
                              style: AppTypography.displaySmall.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          if (banner.subtitle != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              banner.subtitle!,
                              style: AppTypography.bodyMedium.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),

        // Page indicator dots
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              widget.banners.length,
              (i) => AnimatedContainer(
                duration: AppSpacing.animFast,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == widget.currentIndex ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == widget.currentIndex
                      ? Colors.white
                      : Colors.white38,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Category Strip ─────────────────────────────────────────────

class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip({required this.categories});

  final List<CategoryModel> categories;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      itemCount: categories.length,
      separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
      itemBuilder: (_, i) {
        final cat = categories[i];
        return GestureDetector(
          onTap: () => context.push('/categories/${cat.id}'),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.blushRoseLight,
                  shape: BoxShape.circle,
                ),
                child: cat.imageUrl != null
                    ? ClipOval(
                        child: NiharaImage(
                          url: cat.imageUrl!,
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Icon(
                        Icons.category_outlined,
                        color: AppColors.blushRose,
                        size: 28,
                      ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 68,
                child: Text(
                  cat.name,
                  style: AppTypography.labelSmall,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Horizontal Product Row ─────────────────────────────────────

class _HorizontalProductRow extends StatelessWidget {
  const _HorizontalProductRow({required this.products});

  final List<ProductModel> products;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      itemCount: products.length,
      separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
      itemBuilder: (_, i) => ProductCard(
        product: products[i],
        width: 160,
        imageHeight: 200,
      ),
    );
  }
}

class _HorizontalProductRowSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      itemCount: 4,
      separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
      itemBuilder: (_, __) => const ProductCardSkeleton(width: 160),
    );
  }
}

class _EmptyBannerPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      color: AppColors.blushRoseLight,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.local_offer_outlined,
              size: 40,
              color: AppColors.blushRose,
            ),
            const SizedBox(height: 8),
            Text(
              'New collection coming soon',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyProductsMessage extends StatelessWidget {
  const _EmptyProductsMessage();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Center(
        child: Text(
          'No products yet — check back soon!',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

// ── 🎁 NEW ARRIVAL PROMO BANNER ─────────────────────────────────

class _PromoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.blushRoseLight,
            AppColors.blushRose.withOpacity(0.3),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.blushRose.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Left Side: Gift Icon with visual border
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.card_giftcard_rounded,
              color: AppColors.blushRose,
              size: 26,
            ),
          ),
          const SizedBox(width: AppSpacing.md),

          // Center: Promo Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GRAND OPENING CELEBRATION',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.blushRose,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Claim 20% off your first card purchase!',
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),

          // Right Side: Action Button
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('🎉 Promo Code SUITS20 copied to clipboard!'),
                  backgroundColor: AppColors.textPrimary,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.textPrimary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Claim', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
