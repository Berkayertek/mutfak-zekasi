// lib/screens/login_screen.dart (YENİ TASARIMLI HALİ)

import 'package:flutter/material.dart';
import 'package:mutfak_zekasi/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onSwitchToRegister;
  const LoginScreen({Key? key, required this.onSwitchToRegister}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthService _authService = AuthService();

  void _login() async { /* ... içeriği aynı ... */ }

  @override
  Widget build(BuildContext context) {
    // Artık Scaffold yok, sadece formun kendisi var.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25.0),
      child: Column(
        children: [
          // E-posta alanı
          TextField(
            controller: _emailController,
            decoration: InputDecoration(
              hintText: "E-posta",
              fillColor: Colors.grey[200],
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 10),

          // Şifre alanı
          TextField(
            controller: _passwordController,
            decoration: InputDecoration(
              hintText: "Şifre",
              fillColor: Colors.grey[200],
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            obscureText: true,
          ),
          const SizedBox(height: 20),

          // Giriş Yap butonu
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _login,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text("Giriş Yap", style: TextStyle(fontSize: 18)),
            ),
          ),
          const SizedBox(height: 10),

          // Kayıt Ol ekranına geçiş butonu
          TextButton(
            onPressed: widget.onSwitchToRegister,
            child: Text(
              "Hesabın yok mu? Kayıt Ol",
              style: TextStyle(color: Colors.white.withOpacity(0.8)),
            ),
          )
        ],
      ),
    );
  }
}