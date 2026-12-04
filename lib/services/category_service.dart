import 'package:supabase_flutter/supabase_flutter.dart';
import '../models.dart';

class CategoryService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Category>> getAll() async {
    final res = await _client
        .from('categories')
        .select()
        .order('created_at', ascending: true);
    return (res as List<dynamic>).map((e) => Category.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Category>> getByType(String type) async {
    final res = await _client
        .from('categories')
        .select()
        .eq('type', type)
        .order('created_at', ascending: true);
    return (res as List<dynamic>).map((e) => Category.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Category> create(Category category) async {
    final res = await _client
        .from('categories')
        .insert(category.toJson())
        .select()
        .single();
    return Category.fromJson(res);
  }

  Future<Category> update(Category category) async {
    final res = await _client
        .from('categories')
        .update(category.toJson())
        .eq('id', category.id)
        .select()
        .single();
    return Category.fromJson(res);
  }

  Future<void> delete(String id) async {
    await _client.from('categories').delete().eq('id', id);
  }
}