import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/nihara_app_bar.dart';
import '../../core/widgets/nihara_button.dart';
import '../../providers/address_provider.dart';

class AddressListScreen extends ConsumerWidget {
  const AddressListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addressesAsync = ref.watch(addressesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const NiharaAppBar(title: 'Saved Addresses', actions: []),
      body: SafeArea(
        child: addressesAsync.when(
          data: (addresses) {
            if (addresses.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.location_off_outlined,
                        size: 60, color: AppColors.textSecondary),
                    const SizedBox(height: AppSpacing.md),
                    const Text('No saved addresses yet.'),
                    const SizedBox(height: AppSpacing.lg),
                    NiharaButton(
                      label: 'Add New Address',
                      onPressed: () => context.push('/address/new'),
                    ),
                  ],
                ),
              );
            }

            return ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                ...addresses.map((address) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    padding: const EdgeInsets.all(AppSpacing.md),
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
                            Text(address.name, style: AppTypography.labelLarge),
                            if (address.isDefault)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.textPrimary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text('Default',
                                    style: AppTypography.labelSmall.copyWith(
                                        color: AppColors.textPrimary)),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          '${address.line1}, ${address.line2 != null && address.line2!.isNotEmpty ? '${address.line2}, ' : ''}${address.city}, ${address.state} - ${address.pinCode}',
                          style: AppTypography.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(address.phone,
                            style: AppTypography.bodySmall
                                .copyWith(color: AppColors.textSecondary)),
                        if (!address.isDefault) ...[
                          const Divider(height: AppSpacing.lg),
                          TextButton(
                            onPressed: () {
                              ref
                                  .read(addressNotifierProvider.notifier)
                                  .setDefaultAddress(address.id);
                            },
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text('Set as Default',
                                style: TextStyle(color: AppColors.textPrimary)),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
                const SizedBox(height: AppSpacing.xl),
                NiharaButton(
                  label: 'Add New Address',
                  onPressed: () => context.push('/address/new'),
                ),
                const SizedBox(height: AppSpacing.xxl),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
        ),
      ),
    );
  }
}
