import 'package:flutter/material.dart';
import 'package:aetherquest_rpg_character_management_app/services/auth_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Register")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              TextFormField(
                controller: _emailController,
                validator: (v) =>
                    v != null && v.contains('@') ? null : "Invalid email",
                decoration: const InputDecoration(labelText: "Email"),
              ),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                validator: (v) {
                  if (v == null || v.length < 8) return "Min 8 chars";
                  if (!RegExp(r'(?4=.*[A-Z])(?=.*[0-9])').hasMatch(v)) {
                    return "Weak password";
                  }
                  return null;
                },
                decoration: const InputDecoration(labelText: "Password"),
              ),
              TextFormField(
                controller: _confirmController,
                obscureText: true,
                validator: (v) =>
                    v == _passwordController.text ? null : "Passwords mismatch",
                decoration:
                    const InputDecoration(labelText: "Confirm Password"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    await _authService.register(
                      context,
                      _emailController.text,
                      _passwordController.text,
                    );
                    Navigator.pop(context);
                  }
                },
                child: const Text("Register"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
