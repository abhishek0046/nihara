import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order_model.dart';
import 'auth_provider.dart';

final _supabase = Supabase.instance.client;

/// Provider for user's order history
final userOrdersProvider = FutureProvider<List<OrderModel>>((ref) async {
  final user = ref.watch(authStateProvider).value?.session?.user;
  if (user == null) return [];

  final response = await _supabase
      .from('orders')
      .select('*, order_items(*)')
      .eq('user_id', user.id)
      .order('created_at', ascending: false);

  return (response as List).map((e) => OrderModel.fromJson(e)).toList();
});

/// Provider for a specific order's details
final orderDetailsProvider = FutureProvider.family<OrderModel, String>((ref, orderId) async {
  final response = await _supabase
      .from('orders')
      .select('*, order_items(*)')
      .eq('id', orderId)
      .single();

  return OrderModel.fromJson(response);
});
