import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/nihara_app_bar.dart';
import '../../core/widgets/nihara_bottom_nav.dart';
import '../../core/widgets/nihara_button.dart';
import '../../core/widgets/nihara_image.dart';
import '../../core/services/auth_service.dart';
import '../../providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const NiharaAppBar(title: 'Profile', showSearch: false),
      body: profileAsync.when(
        data: (profile) => _ProfileContent(profile: profile),
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(
          child: Text('Failed to load profile'),
        ),
      ),
      bottomNavigationBar: const NiharaBottomNav(currentIndex: 4),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({required this.profile});

  final dynamic profile; // ProfileModel or null

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        // ── Avatar + Name ──────────────────────────────
        Center(
          child: Column(
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.blushRoseLight,
                  border: Border.all(color: AppColors.divider, width: 2),
                ),
                child: profile?.avatarUrl != null
                    ? ClipOval(
                        child: NiharaImage(
                          url: profile!.avatarUrl!,
                          width: 90,
                          height: 90,
                        ),
                      )
                    : const Icon(
                        Icons.person_rounded,
                        size: 44,
                        color: AppColors.blushRose,
                      ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                profile?.displayName ?? 'Welcome',
                style: AppTypography.headingMedium,
              ),
              const SizedBox(height: 4),
              Text(
                AuthService.currentUser?.email ?? '',
                style: AppTypography.bodySmall,
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.xl),

        // ── Menu Items ─────────────────────────────────
        _MenuSection(title: 'My Account', items: [
          _MenuItem(
            icon: Icons.shopping_bag_outlined,
            label: 'My Orders',
            onTap: () => context.push('/orders'),
          ),
          _MenuItem(
            icon: Icons.favorite_border_rounded,
            label: 'Wishlist',
            onTap: () => context.push('/wishlist'),
          ),
          _MenuItem(
            icon: Icons.location_on_outlined,
            label: 'Saved Addresses',
            onTap: () => context.push('/addresses'),
          ),
          if (profile?.role == 'admin') ...[
            _MenuItem(
              icon: Icons.admin_panel_settings_outlined,
              label: 'Admin Panel',
              onTap: () => context.push('/admin'),
            ),
          ],
        ]),

        const SizedBox(height: AppSpacing.md),

        _MenuSection(title: 'Settings', items: [
          _MenuItem(
            icon: Icons.lock_outline_rounded,
            label: 'Change Password',
            onTap: () => context.push('/forgot-password'),
          ),
          _MenuItem(
            icon: Icons.help_outline_rounded,
            label: 'Help & Support',
            onTap: () {},
          ),
          _MenuItem(
            icon: Icons.info_outline_rounded,
            label: 'About Nihara',
            onTap: () {},
          ),
        ]),

        const SizedBox(height: AppSpacing.xl),

        // ── Sign Out ───────────────────────────────────
        NiharaButton(
          label: 'SIGN OUT',
          variant: NiharaButtonVariant.secondary,
          onPressed: () async {
            await AuthService.signOut();
            if (context.mounted) context.go('/login');
          },
          isFullWidth: true,
        ),

        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }
}

class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.title, required this.items});

  final String title;
  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: 4,
            bottom: AppSpacing.xs,
          ),
          child: Text(
            title.toUpperCase(),
            style: AppTypography.labelSmall.copyWith(
              letterSpacing: 1.5,
              color: AppColors.textTertiary,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          ),
          child: Column(
            children: items.map((item) {
              final isLast = item == items.last;
              return Column(
                children: [
                  item,
                  if (!isLast)
                    const Divider(
                      height: 1,
                      indent: 52,
                      color: AppColors.divider,
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.textSecondary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(label, style: AppTypography.bodyMedium),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
