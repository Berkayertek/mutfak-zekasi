// lib/main.dart (YENİ RENK PALETİYLE TAM VE GÜNCEL HALİ)

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mutfak_zekasi/firebase_options.dart';
import 'package:mutfak_zekasi/widgets/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Önce temel bir tema oluşturalım.
    final baseTheme = ThemeData(brightness: Brightness.light);

    // YENİ RENKLERİMİZİ TANIMLAYALIM
    const Color deepSeaGreen = Color(0xFF2D3E40);
    const Color pastelAqua = Color(0xFFB0E0EF);

    return MaterialApp(
      title: 'Mutfak Zekâsı',
      theme: ThemeData(
        useMaterial3: true,
        // YENİ RENK PALETİ
        colorScheme: ColorScheme.fromSeed(
          seedColor: deepSeaGreen, // Ana rengimiz olarak koyu yeşil-mavi tonunu kullanıyoruz
          brightness: Brightness.light,
        ),
        
        // Arka plan rengini açık ve ferah olan Pastel Aqua yapıyoruz.
        scaffoldBackgroundColor: pastelAqua,

        // Yazı tiplerimiz aynı kalabilir, bu renklerle uyumlu olacaktır.
        textTheme: GoogleFonts.latoTextTheme(baseTheme.textTheme).copyWith(
          titleLarge: GoogleFonts.lora(textStyle: baseTheme.textTheme.titleLarge),
          headlineSmall: GoogleFonts.lora(textStyle: baseTheme.textTheme.headlineSmall),
          headlineMedium: GoogleFonts.lora(textStyle: baseTheme.textTheme.headlineMedium),
          bodyMedium: GoogleFonts.lato(textStyle: baseTheme.textTheme.bodyMedium),
        ),

        // AppBar temasını yeni renklerimize göre özelleştiriyoruz.
        appBarTheme: AppBarTheme(
          backgroundColor: deepSeaGreen, // AppBar arka planı koyu renk
          foregroundColor: Colors.white, // AppBar üzerindeki başlık ve ikonlar beyaz renk
          titleTextStyle: GoogleFonts.lora(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white, // Başlık rengi beyaz
          ),
          iconTheme: const IconThemeData(
            color: Colors.white, // Geri tuşu gibi ikonlar beyaz
          ),
        ),

        // Buton temasını da ana rengimize göre ayarlayalım.
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: deepSeaGreen, // Butonların arka planı
            foregroundColor: Colors.white, // Butonların üzerindeki yazı
          ),
        ),
      ),
      debugShowCheckedModeBanner: false,
      home: const AuthGate(),
    );
  }
}