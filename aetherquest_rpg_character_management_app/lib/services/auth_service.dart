import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> login(
    BuildContext context,
    String email,
    String password,
  ) async {
    try {
      final res = await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password.trim(),
      );

      if (res.session == null) {
        _showSnackBar(context, 'Invalid login credentials');
      }
    } on AuthException catch (e) {
      _showSnackBar(context, e.message);
    } catch (e) {
      _showSnackBar(context, 'Unexpected error occurred');
    }
  }

  Future<void> register(
    BuildContext context,
    String email,
    String password,
  ) async {
    try {
      await _supabase.auth.signUp(
        email: email.trim(),
        password: password.trim(),
      );

      _showSnackBar(
        context,
        'Registration successful! Please verify your email.',
      );
    } on AuthException catch (e) {
      _showSnackBar(context, e.message);
    } catch (e) {
      _showSnackBar(context, 'Unexpected error occurred');
    }
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
