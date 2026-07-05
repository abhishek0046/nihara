import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/address_model.dart';
import 'cart_wishlist_provider.dart';

final _supabase = Supabase.instance.client;

class CheckoutState {
  final AddressModel? selectedAddress;
  final String? promoCode;
  final double discountAmount;
  final String paymentMethod; // 'cod' or 'razorpay'
  final bool isLoading;
  final String? error;

  const CheckoutState({
    this.selectedAddress,
    this.promoCode,
    this.discountAmount = 0.0,
    this.paymentMethod = 'cod',
    this.isLoading = false,
    this.error,
  });

  CheckoutState copyWith({
    AddressModel? selectedAddress,
    String? promoCode,
    double? discountAmount,
    String? paymentMethod,
    bool? isLoading,
    String? error,
  }) {
    return CheckoutState(
      selectedAddress: selectedAddress ?? this.selectedAddress,
      promoCode: promoCode ?? this.promoCode,
      discountAmount: discountAmount ?? this.discountAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class CheckoutNotifier extends StateNotifier<CheckoutState> {
  CheckoutNotifier(this.ref) : super(const CheckoutState());
  final Ref ref;

  void selectAddress(AddressModel address) {
    state = state.copyWith(selectedAddress: address);
  }

  void setPaymentMethod(String method) {
    state = state.copyWith(paymentMethod: method);
  }

  Future<void> applyPromoCode(String code) async {
    // Basic mock implementation for promo code
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _supabase
          .from('promo_codes')
          .select()
          .eq('code', code.toUpperCase())
          .eq('is_active', true)
          .maybeSingle();

      if (response == null) {
        state = state.copyWith(isLoading: false, error: 'Invalid or expired promo code');
        return;
      }

      final discountType = response['discount_type'];
      final discountValue = (response['discount_value'] as num).toDouble();
      
      final cartTotal = ref.read(cartProvider.notifier).subtotal;
      double appliedDiscount = 0;

      if (discountType == 'percentage') {
        appliedDiscount = cartTotal * (discountValue / 100);
      } else {
        appliedDiscount = discountValue;
      }

      state = state.copyWith(
        isLoading: false,
        promoCode: code.toUpperCase(),
        discountAmount: appliedDiscount,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void removePromoCode() {
    state = state.copyWith(promoCode: null, discountAmount: 0, error: null);
  }

  Future<String?> placeOrder() async {
    if (state.selectedAddress == null) {
      state = state.copyWith(error: 'Please select a delivery address');
      return null;
    }

    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      final cartItems = ref.read(cartProvider);
      if (cartItems.isEmpty) throw Exception('Cart is empty');

      final cartTotal = ref.read(cartProvider.notifier).subtotal;
      final deliveryFee = cartTotal > 2000 ? 0.0 : 99.0;
      final finalTotal = cartTotal + deliveryFee - state.discountAmount;

      // Create Order
      final orderResponse = await _supabase.from('orders').insert({
        'user_id': user.id,
        'address_snapshot': state.selectedAddress!.toJson(),
        'subtotal': cartTotal,
        'discount': state.discountAmount,
        'delivery_fee': deliveryFee,
        'total': finalTotal,
        'payment_method': state.paymentMethod,
        'payment_status': state.paymentMethod == 'cod' ? 'pending' : 'paid',
        'status': 'confirmed',
      }).select().single();

      final orderId = orderResponse['id'];

      // Insert Order Items
      final orderItemsData = cartItems.map((item) => {
        'order_id': orderId,
        'product_id': item.productId,
        'variant_id': item.variantId,
        'product_name': item.productName,
        'color_name': item.colorName,
        'size': item.size,
        'quantity': item.quantity,
        'unit_price': item.unitPrice,
        'line_total': item.unitPrice * item.quantity,
        'image_url': item.imageUrl,
      }).toList();

      await _supabase.from('order_items').insert(orderItemsData);

      // Clear Cart
      ref.read(cartProvider.notifier).clear();
      
      state = state.copyWith(isLoading: false);
      return orderId;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }
}

final checkoutProvider = StateNotifierProvider<CheckoutNotifier, CheckoutState>((ref) {
  return CheckoutNotifier(ref);
});
