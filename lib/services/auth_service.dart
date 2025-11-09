import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get current user
  User? get currentUser => _supabase.auth.currentUser;

  // Get auth state changes
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  // Send SMS OTP (Dev Mode - No actual SMS sent)
  Future<void> sendOtpToPhone(String phoneNumber) async {
    // In dev mode, we simulate sending OTP
    // No actual SMS is sent - user will use code 123456
    await Future.delayed(const Duration(milliseconds: 500));
    // Success - proceed to OTP verification screen
  }

  // Verify SMS OTP (Dev Mode - Fixed code 123456)
  Future<AuthResponse> verifyOtp({
    required String phoneNumber,
    required String token,
  }) async {
    try {
      // Dev mode: Check if token is 123456
      if (token == '123456') {
        // Extract country code and phone number
        // Format expected: +1234567890
        String countryCode = '+1'; // Default
        String number = phoneNumber;

        // Try to parse country code (assuming format like +1234567890)
        if (phoneNumber.startsWith('+')) {
          // Extract country code (1-3 digits after +)
          final match = RegExp(r'^\+(\d{1,3})(.+)$').firstMatch(phoneNumber);
          if (match != null) {
            countryCode = '+${match.group(1)}';
            number = match.group(2) ?? '';
          }
        }

        // Remove all non-digit characters from phone number
        final normalized = number.replaceAll(RegExp(r'[^0-9]'), '');

        // Create deterministic dev credentials based on phone number
        final devEmail = '$normalized@dev.safepath.local';
        final devPassword = 'dev-$countryCode$normalized';

        // Try to sign in first
        try {
          final response = await _supabase.auth.signInWithPassword(
            email: devEmail,
            password: devPassword,
          );
          return response;
        } catch (signInError) {
          // If sign in fails, create new account
          final response = await _supabase.auth.signUp(
            email: devEmail,
            password: devPassword,
            data: {'phone_number': phoneNumber, 'dev_mode': true},
          );

          if (response.user == null) {
            throw Exception('Failed to create dev account');
          }

          return response;
        }
      } else {
        throw Exception('Invalid OTP. Use 123456 for dev mode.');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Sign in with email/password (Dev mode)
  Future<AuthResponse> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  // Check if user is authenticated
  bool isAuthenticated() {
    return _supabase.auth.currentUser != null;
  }
}
