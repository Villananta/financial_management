import 'package:supabase_flutter/supabase_flutter.dart';
import '../models.dart';

class TransactionService {
  SupabaseClient get _client => Supabase.instance.client;

  Future<List<TransactionItem>> getAll({
    DateTime? startDate,
    DateTime? endDate,
    String? walletId,
    String? categoryId,
    String? type,
  }) async {
    var query = _client.from('transactions').select();

    if (startDate != null) {
      query = query.gte('transaction_date', _dateToString(startDate));
    }
    if (endDate != null) {
      query = query.lte('transaction_date', _dateToString(endDate));
    }
    if (walletId != null) {
      query = query.or('wallet_id.eq.$walletId,target_wallet_id.eq.$walletId');
    }
    if (categoryId != null) {
      query = query.eq('category_id', categoryId);
    }
    if (type != null) {
      query = query.eq('type', type);
    }

    final res = await query
        .order('transaction_date', ascending: false)
        .order('created_at', ascending: false);
    return (res as List<dynamic>).map((e) => TransactionItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<TransactionItem> create(TransactionItem tx) async {
    final res = await _client
        .from('transactions')
        .insert(tx.toJson())
        .select()
        .single();
    return TransactionItem.fromJson(res);
  }

  Future<TransactionItem> update(TransactionItem tx) async {
    final res = await _client
        .from('transactions')
        .update(tx.toJson())
        .eq('id', tx.id)
        .select()
        .single();
    return TransactionItem.fromJson(res);
  }

  Future<void> delete(String id) async {
    await _client.from('transactions').delete().eq('id', id);
  }

  Future<MonthlySummary> getMonthlySummary(int year, int month) async {
    final res = await _client.rpc('get_monthly_summary', params: {
      'p_year': year,
      'p_month': month,
    });
    final row = (res as List<dynamic>).firstOrNull;
    return MonthlySummary.fromJson(row as Map<String, dynamic>? ?? {});
  }

  String _dateToString(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
}