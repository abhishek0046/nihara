import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product_model.dart';

final _supabase = Supabase.instance.client;

// ── Product List Providers ────────────────────────────────────

/// All active products with images and variants.
final productsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final data = await _supabase
      .from('products')
      .select('*, product_images(*), product_variants(*)')
      .eq('status', 'active')
      .order('created_at', ascending: false);

  return (data as List).map((e) => ProductModel.fromMap(e)).toList();
});

/// Products filtered by category.
final productsByCategoryProvider =
    FutureProvider.family<List<ProductModel>, String>((ref, categoryId) async {
  final data = await _supabase
      .from('products')
      .select('*, product_images(*), product_variants(*)')
      .eq('status', 'active')
      .eq('category_id', categoryId)
      .order('created_at', ascending: false);

  return (data as List).map((e) => ProductModel.fromMap(e)).toList();
});

/// New arrivals — latest 8 active products.
final newArrivalsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final data = await _supabase
      .from('products')
      .select('*, product_images(*), product_variants(*)')
      .eq('status', 'active')
      .order('created_at', ascending: false)
      .limit(8);

  return (data as List).map((e) => ProductModel.fromMap(e)).toList();
});

/// Single product by ID with full details.
final productByIdProvider =
    FutureProvider.family<ProductModel?, String>((ref, productId) async {
  final data = await _supabase
      .from('products')
      .select('*, product_images(*), product_variants(*)')
      .eq('id', productId)
      .maybeSingle();

  if (data == null) return null;
  return ProductModel.fromMap(data);
});

// ── Search Provider ───────────────────────────────────────────

/// Search products by query string (name/tags).
final searchProductsProvider =
    FutureProvider.family<List<ProductModel>, String>((ref, query) async {
  if (query.trim().isEmpty) return [];

  final data = await _supabase
      .from('products')
      .select('*, product_images(*), product_variants(*)')
      .eq('status', 'active')
      .ilike('name', '%$query%')
      .limit(20);

  return (data as List).map((e) => ProductModel.fromMap(e)).toList();
});
