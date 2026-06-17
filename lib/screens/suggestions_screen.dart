// lib/screens/suggestions_screen.dart (YENİ VE MODERN TASARIMLI HALİ)

import 'package:flutter/material.dart';
import 'package:mutfak_zekasi/models/recipe.dart';
import 'package:mutfak_zekasi/screens/recipe_detail_screen.dart';
import 'package:mutfak_zekasi/services/recipe_service.dart';

class SuggestionsScreen extends StatefulWidget {
  const SuggestionsScreen({Key? key}) : super(key: key);

  @override
  State<SuggestionsScreen> createState() => _SuggestionsScreenState();
}

class _SuggestionsScreenState extends State<SuggestionsScreen> {
  final RecipeService _recipeService = RecipeService();
  late Future<List<Recipe>> _suggestedRecipes;

  @override
  void initState() {
    super.initState();
    _suggestedRecipes = _recipeService.getSuggestedRecipes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Yemek Önerileri"),
      ),
      // FutureBuilder ile verilerin yüklenmesini bekliyoruz (değişiklik yok)
      body: FutureBuilder<List<Recipe>>(
        future: _suggestedRecipes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Bir hata oluştu: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("Malzemelerinizle eşleşen bir tarif bulunamadı."),
            );
          }

          final recipes = snapshot.data!;
          
          // --- DEĞİŞİKLİK BURADA BAŞLIYOR ---
          // Basit ListView yerine, daha şık bir GridView kullanıyoruz.
          return GridView.builder(
            padding: const EdgeInsets.all(12.0), // Grid'in kenarlarında boşluk
            // Grid yapısını tanımlıyoruz:
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // Yatayda 2 kart olacak
              crossAxisSpacing: 12.0, // Kartlar arası yatay boşluk
              mainAxisSpacing: 12.0, // Kartlar arası dikey boşluk
              childAspectRatio: 0.8, // Kartların en-boy oranı (dikey olarak daha uzun)
            ),
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              final recipe = recipes[index];
              // Her bir tarif için özel RecipeCard widget'ımızı çağırıyoruz.
              return RecipeCard(recipe: recipe);
            },
          );
        },
      ),
    );
  }
}

// --- YENİ VE ÖZEL WIDGET: RECIPE CARD ---
// Bu widget, tek bir tarif kartının nasıl görüneceğini tanımlar.

class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  const RecipeCard({Key? key, required this.recipe}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Tıklanabilir yapmak için GestureDetector kullanıyoruz.
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RecipeDetailScreen(recipe: recipe),
          ),
        );
      },
      child: ClipRRect( // Kenarları yuvarlatılmış bir kutu oluşturur
        borderRadius: BorderRadius.circular(16.0),
        child: Stack( // Widget'ları üst üste bindirmek için Stack kullanıyoruz
          fit: StackFit.expand, // İçindeki elemanların tüm alanı kaplamasını sağlar
          children: [
            // 1. KATMAN: Resim (veya resim yoksa yer tutucu)
            // FadeInImage ile resim yüklenirken hoş bir animasyon ekliyoruz.
            FadeInImage(
              placeholder: const AssetImage('assets/placeholder.png'), // Bu dosyayı birazdan ekleyeceğiz
              image: NetworkImage(recipe.imageUrl),
              fit: BoxFit.cover, // Resmin kutuya tam sığmasını sağlar
              // Resim yüklenirken bir hata olursa, placeholder'ı göstermeye devam et
              imageErrorBuilder: (context, error, stackTrace) {
                return Image.asset('assets/placeholder.png', fit: BoxFit.cover);
              },
            ),

            // 2. KATMAN: Resmin üzerine koyu bir gradyan efekti
            // Bu, alttaki yazının daha okunaklı olmasını sağlar.
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  stops: const [0.0, 0.4],
                ),
              ),
            ),

            // 3. KATMAN: Tarifin adı
            Positioned(
              bottom: 10.0,
              left: 10.0,
              right: 10.0,
              child: Text(
                recipe.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2, // Başlık en fazla iki satır olabilir
                overflow: TextOverflow.ellipsis, // Taşarsa ... ile bitir
              ),
            ),
          ],
        ),
      ),
    );
  }
}