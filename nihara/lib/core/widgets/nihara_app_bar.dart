import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../../providers/cart_wishlist_provider.dart';
import '../../config/app_config.dart';

/// App bar for the main shopping screens.
/// Shows brand name + search + cart badge.
class NiharaAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const NiharaAppBar({
    super.key,
    this.showSearch = true,
    this.title,
    this.centerTitle = false,
    this.leading,
    this.actions,
  });

  final bool showSearch;
  final String? title;
  final bool centerTitle;
  final Widget? leading;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(cartItemCountProvider);

    return Container(
      height: 60,
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
            ] else if (Navigator.of(context).canPop()) ...[
              _BackButton(),
            ] else ...[
              const SizedBox(width: AppSpacing.md),
            ],

            if (title != null) ...[
              Text(
                title!,
                style: centerTitle
                    ? AppTypography.headingMedium
                    : AppTypography.brandName.copyWith(fontSize: 18),
              ),
            ] else ...[
              Text(
                AppConfig.brandName,
                style: AppTypography.brandName.copyWith(fontSize: 18),
              ),
            ],

            const Spacer(),

            if (actions != null)
              ...actions!
            else ...[
              if (showSearch)
                _IconBtn(
                  icon: Icons.search_rounded,
                  onTap: () => context.push('/search'),
                ),
              _CartIconBtn(cartCount: cartCount),
              const SizedBox(width: AppSpacing.xs),
            ],
          ],
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.pop(),
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        child: const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 20,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Icon(icon, size: 22, color: AppColors.textPrimary),
      ),
    );
  }
}

class _CartIconBtn extends StatelessWidget {
  const _CartIconBtn({required this.cartCount});
  final int cartCount;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/cart'),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              size: 22,
              color: AppColors.textPrimary,
            ),
            if (cartCount > 0)
              Positioned(
                top: 8,
                right: 8,
                child: AnimatedScale(
                  scale: cartCount > 0 ? 1 : 0,
                  duration: AppSpacing.animFast,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: AppColors.goldAccent,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        cartCount > 9 ? '9+' : '$cartCount',
                        style: AppTypography.labelSmall.copyWith(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
