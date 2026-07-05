import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/cart_item_model.dart';
import 'auth_provider.dart';

// ── Cart Provider ─────────────────────────────────────────────

class CartNotifier extends Notifier<List<CartItemModel>> {
  @override
  List<CartItemModel> build() => [];

  void addItem(CartItemModel item) {
    final index = state.indexWhere((e) => e.key == item.key);
    if (index >= 0) {
      final updated = [...state];
      updated[index] = updated[index].copyWith(
        quantity: updated[index].quantity + item.quantity,
      );
      state = updated;
    } else {
      state = [...state, item];
    }
  }

  void removeItem(String key) {
    state = state.where((e) => e.key != key).toList();
  }

  void updateQuantity(String key, int quantity) {
    if (quantity <= 0) {
      removeItem(key);
      return;
    }
    state = state.map((e) {
      if (e.key == key) return e.copyWith(quantity: quantity);
      return e;
    }).toList();
  }

  void clear() => state = [];

  double get subtotal =>
      state.fold(0, (sum, item) => sum + item.lineTotal);

  int get itemCount =>
      state.fold(0, (sum, item) => sum + item.quantity);

  bool containsProduct(String productId) =>
      state.any((e) => e.productId == productId);
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItemModel>>(
  CartNotifier.new,
);

final cartSubtotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (sum, item) => sum + item.lineTotal);
});

final cartItemCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (sum, item) => sum + item.quantity);
});

// ── Wishlist Provider ─────────────────────────────────────────

class WishlistNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final user = ref.watch(currentUserProvider);
    if (user == null) return {};

    final data = await Supabase.instance.client
        .from('wishlists')
        .select('product_id')
        .eq('user_id', user.id);

    return (data as List).map((e) => e['product_id'] as String).toSet();
  }

  Future<void> toggle(String productId) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final current = state.valueOrNull ?? {};
    final isWishlisted = current.contains(productId);

    // Optimistic update
    state = AsyncData(
      isWishlisted
          ? (Set.from(current)..remove(productId))
          : (Set.from(current)..add(productId)),
    );

    try {
      if (isWishlisted) {
        await Supabase.instance.client
            .from('wishlists')
            .delete()
            .eq('user_id', user.id)
            .eq('product_id', productId);
      } else {
        await Supabase.instance.client.from('wishlists').insert({
          'user_id': user.id,
          'product_id': productId,
        });
      }
    } catch (_) {
      // Revert on error
      state = AsyncData(current);
    }
  }

  bool isWishlisted(String productId) =>
      state.valueOrNull?.contains(productId) ?? false;
}

final wishlistProvider =
    AsyncNotifierProvider<WishlistNotifier, Set<String>>(
  WishlistNotifier.new,
);
