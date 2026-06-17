// lib/screens/register_screen.dart (YENİ TASARIMLI HALİ)

import 'package:flutter/material.dart';
import 'package:mutfak_zekasi/services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  final VoidCallback onSwitchToLogin;
  const RegisterScreen({Key? key, required this.onSwitchToLogin}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthService _authService = AuthService();

  void _register() async { /* ... içeriği aynı ... */ }

  @override
  Widget build(BuildContext context) {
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

          // Kayıt Ol butonu
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _register,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text("Kayıt Ol", style: TextStyle(fontSize: 18)),
            ),
          ),
          const SizedBox(height: 10),

          // Giriş Yap ekranına geçiş butonu
          TextButton(
            onPressed: widget.onSwitchToLogin,
            child: Text(
              "Zaten hesabın var mı? Giriş Yap",
              style: TextStyle(color: Colors.white.withOpacity(0.8)),
            ),
          )
        ],
      ),
    );
  }
}