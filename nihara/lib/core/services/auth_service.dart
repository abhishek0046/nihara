import 'package:supabase_flutter/supabase_flutter.dart';

/// Convenience accessor for the Supabase client instance.
final supabase = Supabase.instance.client;

/// Auth-related service methods wrapping Supabase Auth.
class AuthService {
  AuthService._();

  static SupabaseClient get _client => supabase;

  /// Current authenticated user, or null.
  static User? get currentUser => _client.auth.currentUser;

  /// Whether the user is currently signed in.
  static bool get isSignedIn => currentUser != null;

  /// Whether the current user's email is verified.
  static bool get isEmailVerified =>
      currentUser?.emailConfirmedAt != null;

  /// Stream of auth state changes.
  static Stream<AuthState> get onAuthStateChange =>
      _client.auth.onAuthStateChange;

  /// Sign up with email and password.
  /// The [fullName] is stored in user metadata and auto-synced to the
  /// profiles table via the database trigger.
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );
  }

  /// Sign in with email and password.
  /// Throws [AuthException] if credentials are invalid or email is unverified.
  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Send a password reset email.
  static Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  /// Resend the verification email for the current pending user.
  static Future<void> resendVerificationEmail(String email) async {
    await _client.auth.resend(
      type: OtpType.signup,
      email: email,
    );
  }

  /// Sign out the current user.
  static Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Check if the current user has admin role.
  static Future<bool> isAdmin() async {
    if (!isSignedIn) return false;
    try {
      final profile = await _client
          .from('profiles')
          .select('role')
          .eq('id', currentUser!.id)
          .single();
      return profile['role'] == 'admin';
    } catch (_) {
      return false;
    }
  }
}
