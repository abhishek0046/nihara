import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import 'admin_orders_screen.dart';
import 'admin_products_screen.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Basic responsive layout: sidebar for wide screens, drawer for narrow
    final isWide = MediaQuery.of(context).size.width >= 800;

    final sideMenu = Container(
      width: 250,
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.divider)),
            ),
            child: Text(
              'NIHARA ADMIN',
              style: AppTypography.brandName.copyWith(fontSize: 20),
            ),
          ),
          _DrawerItem(
            icon: Icons.dashboard_rounded,
            title: 'Dashboard',
            isSelected: _selectedIndex == 0,
            onTap: () => setState(() => _selectedIndex = 0),
          ),
          _DrawerItem(
            icon: Icons.shopping_cart_rounded,
            title: 'Orders',
            isSelected: _selectedIndex == 1,
            onTap: () => setState(() => _selectedIndex = 1),
          ),
          _DrawerItem(
            icon: Icons.inventory_2_rounded,
            title: 'Products',
            isSelected: _selectedIndex == 2,
            onTap: () => setState(() => _selectedIndex = 2),
          ),
          _DrawerItem(
            icon: Icons.category_rounded,
            title: 'Categories',
            isSelected: _selectedIndex == 3,
            onTap: () => setState(() => _selectedIndex = 3),
          ),
          const Spacer(),
          const Divider(),
          _DrawerItem(
            icon: Icons.exit_to_app_rounded,
            title: 'Exit Admin',
            isSelected: false,
            onTap: () => context.go('/profile'),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: isWide
          ? null
          : AppBar(
              title: Text('Admin Panel', style: AppTypography.headingMedium),
              backgroundColor: AppColors.surface,
              elevation: 0,
              iconTheme: const IconThemeData(color: AppColors.textPrimary),
            ),
      drawer: isWide ? null : Drawer(child: sideMenu),
      body: Row(
        children: [
          if (isWide) ...[
            sideMenu,
            const VerticalDivider(width: 1),
          ],
          Expanded(
            child: _buildBody(),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return const _AdminDashboardOverview();
      case 1:
        return const AdminOrdersScreen();
      case 2:
        return const AdminProductsScreen();
      case 3:
        return const Center(child: Text('Categories Management - Coming Soon'));
      default:
        return const SizedBox();
    }
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
      ),
      title: Text(
        title,
        style: AppTypography.labelLarge.copyWith(
          color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
        ),
      ),
      selected: isSelected,
      selectedTileColor: AppColors.textPrimary.withOpacity(0.05),
      onTap: () {
        if (!isSelected) onTap();
        if (Scaffold.of(context).isDrawerOpen) {
          Scaffold.of(context).closeDrawer();
        }
      },
    );
  }
}

class _AdminDashboardOverview extends StatelessWidget {
  const _AdminDashboardOverview();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Dashboard', style: AppTypography.displaySmall),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.xl,
            runSpacing: AppSpacing.xl,
            children: [
              _StatCard(title: 'Total Revenue', value: '₹45,230', icon: Icons.currency_rupee_rounded),
              _StatCard(title: 'Active Orders', value: '12', icon: Icons.shopping_bag_outlined),
              _StatCard(title: 'Total Products', value: '154', icon: Icons.inventory_2_outlined),
              _StatCard(title: 'New Users', value: '45', icon: Icons.people_outline_rounded),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text('Recent Orders', style: AppTypography.headingMedium),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.divider),
            ),
            child: const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.xxl),
                child: Text('No recent orders to show.', style: TextStyle(color: AppColors.textSecondary)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
              Icon(icon, color: AppColors.textPrimary, size: 20),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(value, style: AppTypography.displaySmall),
        ],
      ),
    );
  }
}
