import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/category_model.dart';

final _supabase = Supabase.instance.client;

/// All top-level categories ordered by display_order.
final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  final data = await _supabase
      .from('categories')
      .select()
      .isFilter('parent_id', null)
      .order('display_order');

  return (data as List).map((e) => CategoryModel.fromMap(e)).toList();
});

/// Sub-categories of a parent.
final subCategoriesProvider =
    FutureProvider.family<List<CategoryModel>, String>((ref, parentId) async {
  final data = await _supabase
      .from('categories')
      .select()
      .eq('parent_id', parentId)
      .order('display_order');

  return (data as List).map((e) => CategoryModel.fromMap(e)).toList();
});
