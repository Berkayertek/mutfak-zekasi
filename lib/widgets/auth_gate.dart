// lib/widgets/auth_gate.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mutfak_zekasi/screens/auth_screen.dart'; // Birazdan oluşturacağız
import 'package:mutfak_zekasi/screens/home_screen.dart'; // Birazdan oluşturacağız

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Kullanıcı giriş yapmamışsa
        if (!snapshot.hasData) {
          return const AuthScreen();
        }

        // Kullanıcı giriş yapmışsa
        return const HomeScreen();
      },
    );
  }
}