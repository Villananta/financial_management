import 'package:supabase_flutter/supabase_flutter.dart';
import '../models.dart';

class WalletService {
  SupabaseClient get _client => Supabase.instance.client;

  Future<List<Wallet>> getAll() async {
    final res = await _client
        .from('wallets')
        .select()
        .order('created_at', ascending: true);
    return (res as List<dynamic>).map((e) => Wallet.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Wallet> create(Wallet wallet) async {
    final res = await _client
        .from('wallets')
        .insert(wallet.toJson())
        .select()
        .single();
    return Wallet.fromJson(res);
  }

  Future<Wallet> update(Wallet wallet) async {
    final res = await _client
        .from('wallets')
        .update(wallet.toJson())
        .eq('id', wallet.id)
        .select()
        .single();
    return Wallet.fromJson(res);
  }

  Future<void> delete(String id) async {
    await _client.from('wallets').delete().eq('id', id);
  }

  Future<List<WalletBalance>> getBalances() async {
    final res = await _client
        .from('wallet_balances')
        .select()
        .order('name', ascending: true);
    return (res as List<dynamic>).map((e) => WalletBalance.fromJson(e as Map<String, dynamic>)).toList();
  }
}