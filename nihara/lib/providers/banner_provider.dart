import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/banner_model.dart';

final _supabase = Supabase.instance.client;

/// Active banners ordered by display_order.
final bannersProvider = FutureProvider<List<BannerModel>>((ref) async {
  final data = await _supabase
      .from('banners')
      .select()
      .eq('is_active', true)
      .order('display_order');

  return (data as List).map((e) => BannerModel.fromMap(e)).toList();
});
