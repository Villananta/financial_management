import 'package:supabase_flutter/supabase_flutter.dart';

/// Manages Supabase initialization and authentication actions outside UI widgets.
class SupabaseService {
  SupabaseService._();

  static const String _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static const String _supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  static String get _effectiveKey => _supabasePublishableKey.isNotEmpty
      ? _supabasePublishableKey
      : _supabaseAnonKey;

  static bool _initialized = false;

  static bool get hasConfig =>
      _supabaseUrl.isNotEmpty && _effectiveKey.isNotEmpty;

  static bool get isInitialized => _initialized;

  static SupabaseClient get client => Supabase.instance.client;

  static User? get currentUser =>
      _initialized ? client.auth.currentUser : null;

  static Stream<AuthState> get authStateChanges =>
      client.auth.onAuthStateChange;

  /// Initializes Supabase when `--dart-define` credentials are provided.
  /// Returns `false` if credentials are missing so the UI can show setup guidance.
  static Future<bool> initialize() async {
    if (_initialized) return true;
    if (!hasConfig) return false;

    await Supabase.initialize(
      url: _supabaseUrl,
      publishableKey: _effectiveKey,
    );
    _initialized = true;
    return true;
  }

  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  static Future<void> signOut() {
    return client.auth.signOut();
  }
}
