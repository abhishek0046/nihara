import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/nihara_app_bar.dart';
import '../../core/widgets/nihara_button.dart';
import '../../providers/checkout_provider.dart';
import '../../providers/address_provider.dart';
import '../../providers/cart_wishlist_provider.dart';

class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final checkoutState = ref.watch(checkoutProvider);
    final addressesAsync = ref.watch(addressesProvider);
    final cartTotal = ref.watch(cartProvider.notifier).subtotal;

    // Auto-select default address if none selected
    ref.listen(addressesProvider, (previous, next) {
      if (checkoutState.selectedAddress == null &&
          next.hasValue &&
          next.value!.isNotEmpty) {
        final defaultAddress = next.value!
            .firstWhere((a) => a.isDefault, orElse: () => next.value!.first);
        ref.read(checkoutProvider.notifier).selectAddress(defaultAddress);
      }
    });

    final deliveryFee = cartTotal > 2000 ? 0.0 : 99.0;
    final finalTotal = cartTotal + deliveryFee - checkoutState.discountAmount;

    return Scaffold(
      appBar: const NiharaAppBar(title: 'Checkout', actions: []),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Address Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Delivery Address', style: AppTypography.headingMedium),
                  TextButton(
                    onPressed: () => context.push('/address/new'),
                    child: const Text('Add New'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              addressesAsync.when(
                data: (addresses) {
                  if (addresses.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.divider),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child:
                            Text('No addresses found. Please add an address.'),
                      ),
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: addresses.length,
                    itemBuilder: (context, index) {
                      final address = addresses[index];
                      final isSelected =
                          checkoutState.selectedAddress?.id == address.id;
                      return GestureDetector(
                        onTap: () => ref
                            .read(checkoutProvider.notifier)
                            .selectAddress(address),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: isSelected
                                    ? AppColors.textPrimary
                                    : AppColors.divider,
                                width: isSelected ? 2 : 1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isSelected
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_unchecked,
                                color: isSelected
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(address.name,
                                            style: AppTypography.labelLarge),
                                        if (address.isDefault) ...[
                                          const SizedBox(width: AppSpacing.xs),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.textPrimary
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text('Default',
                                                style: TextStyle(
                                                    fontSize: 10,
                                                    color:
                                                        AppColors.textPrimary)),
                                          ),
                                        ]
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${address.line1}, ${address.city}, ${address.state} - ${address.pinCode}',
                                      style: AppTypography.bodySmall.copyWith(
                                          color: AppColors.textSecondary),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(address.phone,
                                        style: AppTypography.bodySmall),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error loading addresses: $e'),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Payment Method
              Text('Payment Method', style: AppTypography.headingMedium),
              const SizedBox(height: AppSpacing.sm),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.divider),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    RadioListTile<String>(
                      title: const Text('Cash on Delivery'),
                      value: 'cod',
                      groupValue: checkoutState.paymentMethod,
                      activeColor: AppColors.textPrimary,
                      onChanged: (val) => ref
                          .read(checkoutProvider.notifier)
                          .setPaymentMethod(val!),
                    ),
                    const Divider(height: 1),
                    RadioListTile<String>(
                      title: const Text('Pay Online (Razorpay)'),
                      subtitle:
                          const Text('Credit/Debit Card, UPI, Netbanking'),
                      value: 'razorpay',
                      groupValue: checkoutState.paymentMethod,
                      activeColor: AppColors.textPrimary,
                      onChanged: (val) => ref
                          .read(checkoutProvider.notifier)
                          .setPaymentMethod(val!),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Order Summary
              Text('Order Summary', style: AppTypography.headingMedium),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal'),
                        Text('₹${cartTotal.toStringAsFixed(2)}',
                            style: AppTypography.labelMedium),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Delivery Fee'),
                        Text(
                            deliveryFee == 0
                                ? 'Free'
                                : '₹${deliveryFee.toStringAsFixed(2)}',
                            style: deliveryFee == 0
                                ? AppTypography.labelMedium
                                    .copyWith(color: AppColors.success)
                                : AppTypography.labelMedium),
                      ],
                    ),
                    if (checkoutState.discountAmount > 0) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Discount (${checkoutState.promoCode})',
                              style: const TextStyle(color: AppColors.success)),
                          Text(
                              '-₹${checkoutState.discountAmount.toStringAsFixed(2)}',
                              style: AppTypography.labelMedium
                                  .copyWith(color: AppColors.success)),
                        ],
                      ),
                    ],
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      child: Divider(),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total', style: AppTypography.headingMedium),
                        Text('₹${finalTotal.toStringAsFixed(2)}',
                            style: AppTypography.headingMedium
                                .copyWith(color: AppColors.textPrimary)),
                      ],
                    ),
                  ],
                ),
              ),

              if (checkoutState.error != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(checkoutState.error!,
                    style: const TextStyle(color: AppColors.error)),
              ],

              const SizedBox(height: AppSpacing.xxl),

              NiharaButton(
                label: checkoutState.paymentMethod == 'cod'
                    ? 'Place Order'
                    : 'Proceed to Pay',
                isLoading: checkoutState.isLoading,
                onPressed: () async {
                  if (checkoutState.selectedAddress == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Please select a delivery address')),
                    );
                    return;
                  }

                  final orderId =
                      await ref.read(checkoutProvider.notifier).placeOrder();
                  if (orderId != null && context.mounted) {
                    if (checkoutState.paymentMethod == 'cod') {
                      context.go('/order-success/$orderId');
                    } else {
                      // TODO: Integrate actual Razorpay SDK here
                      // For now, simulate successful payment
                      context.go('/order-success/$orderId');
                    }
                  }
                },
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
