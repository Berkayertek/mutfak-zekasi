// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:mutfak_zekasi/screens/pantry_screen.dart';
import 'package:mutfak_zekasi/services/auth_service.dart';
import 'package:mutfak_zekasi/screens/suggestions_screen.dart'; // YENİ EKRANI DAHİL ET

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mutfak Zekâsı"),
        actions: [
          // Kiler Sayfası Butonu
          IconButton(
            icon: const Icon(Icons.kitchen),
            tooltip: "Kilerim",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PantryScreen()),
              );
            },
          ),
          // Çıkış Yap Butonu
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Çıkış Yap",
            onPressed: () {
              authService.signOut();
            },
          ),
        ],
      ),
      body: Center(
        // Butonu ve yazıyı dikeyde hizalamak için Column widget'ı kullanıyoruz.
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Hoş Geldiniz!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30), // Yazı ile buton arasına boşluk ekler.
            
            // YENİ EKLENEN BUTON
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                textStyle: const TextStyle(fontSize: 18),
              ),
              onPressed: () {
                // Tıklandığında Öneri Ekranı'na yönlendirir.
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SuggestionsScreen()),
                );
              },
              child: const Text("Ne Pişirebilirim?"),
            ),
          ],
        ),
      ),
    );
  }
}