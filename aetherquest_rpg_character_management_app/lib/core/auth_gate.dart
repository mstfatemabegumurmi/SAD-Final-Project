import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:aetherquest_rpg_character_management_app/screens/login_page.dart';
import 'package:aetherquest_rpg_character_management_app/screens/dashboard.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        // Show loading while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Get current user
        final user = supabase.auth.currentUser;

        // Redirect based on auth
        if (user != null) {
          return const Dashboard();
        } else {
          return const LoginPage();
        }
      },
    );
  }
}
