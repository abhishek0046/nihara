import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/address_model.dart';
import 'auth_provider.dart';

final _supabase = Supabase.instance.client;

/// Fetches addresses for the current user, ordered by is_default descending.
final addressesProvider = FutureProvider<List<AddressModel>>((ref) async {
  final user = ref.watch(authStateProvider).value?.session?.user;
  if (user == null) return [];

  final response = await _supabase
      .from('addresses')
      .select()
      .eq('user_id', user.id)
      .order('is_default', ascending: false)
      .order('created_at', ascending: false);

  return (response as List).map((e) => AddressModel.fromJson(e)).toList();
});

class AddressNotifier extends StateNotifier<AsyncValue<void>> {
  AddressNotifier(this.ref) : super(const AsyncData(null));
  final Ref ref;

  Future<void> addAddress({
    required String name,
    required String phone,
    required String line1,
    String? line2,
    required String city,
    required String stateName,
    required String pinCode,
    bool isDefault = false,
  }) async {
    state = const AsyncLoading();
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      if (isDefault) {
        // Unset other defaults
        await _supabase
            .from('addresses')
            .update({'is_default': false})
            .eq('user_id', user.id)
            .eq('is_default', true);
      }

      await _supabase.from('addresses').insert({
        'user_id': user.id,
        'name': name,
        'phone': phone,
        'line1': line1,
        'line2': line2,
        'city': city,
        'state': stateName,
        'pin_code': pinCode,
        'is_default': isDefault,
      });
      
      ref.invalidate(addressesProvider);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> setDefaultAddress(String addressId) async {
    state = const AsyncLoading();
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      // Unset all first
      await _supabase
          .from('addresses')
          .update({'is_default': false})
          .eq('user_id', user.id);

      // Set the target address as default
      await _supabase
          .from('addresses')
          .update({'is_default': true})
          .eq('id', addressId);

      ref.invalidate(addressesProvider);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

final addressNotifierProvider = StateNotifierProvider<AddressNotifier, AsyncValue<void>>((ref) {
  return AddressNotifier(ref);
});
