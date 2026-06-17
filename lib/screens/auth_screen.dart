// lib/screens/auth_screen.dart (YENİ TASARIMLI HALİ)

import 'package:flutter/material.dart';
import 'package:mutfak_zekasi/screens/login_screen.dart';
import 'package:mutfak_zekasi/screens/register_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool showLoginScreen = true;

  void toggleScreens() {
    setState(() {
      showLoginScreen = !showLoginScreen;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold ile ekranın temel yapısını ve arka plan rengini belirliyoruz.
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary, // Deep Sea Green
      body: Center(
        child: SingleChildScrollView( // Klavye açıldığında taşmayı önler
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Uygulama Logosu veya Adı
              const Icon(Icons.kitchen, size: 80, color: Colors.white),
              const SizedBox(height: 20),
              const Text(
                'Mutfak Zekâsı',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),

              // Giriş veya Kayıt formunu gösteren alan
              if (showLoginScreen)
                LoginScreen(onSwitchToRegister: toggleScreens)
              else
                RegisterScreen(onSwitchToLogin: toggleScreens),
            ],
          ),
        ),
      ),
    );
  }
}