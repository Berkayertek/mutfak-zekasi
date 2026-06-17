// lib/services/recipe_service.dart (TAM VE GÜNCEL HALİ)

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mutfak_zekasi/models/pantry_item.dart';
import 'package:mutfak_zekasi/models/recipe.dart';
import 'package:mutfak_zekasi/services/pantry_service.dart';

class RecipeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final PantryService _pantryService = PantryService();

  Future<List<Recipe>> getSuggestedRecipes() async {
    // 1. Veritabanındaki tüm tarifleri çek
    QuerySnapshot recipeSnapshot = await _firestore.collection('recipes').get();
    List<Recipe> allRecipes = recipeSnapshot.docs
        .map((doc) => Recipe.fromFirestore(doc))
        .toList();

    // 2. Kullanıcının kilerindeki tüm malzemeleri çek
    List<PantryItem> pantryItems = await _pantryService.getPantryItems().first;
    List<String> pantryItemNames = pantryItems.map((item) => item.name.toLowerCase()).toList();

    // 3. Eşleşen tarifleri bul (YENİ VE ZEKİ MANTIK)
    List<Recipe> suggestedRecipes = [];
    for (var recipe in allRecipes) {
      int matchCount = 0;
      
      // Tarifteki her bir malzeme için...
      for (var recipeIngredient in recipe.ingredients) {
        final cleanRecipeIngredient = recipeIngredient.toLowerCase();
        
        // ...kilerdeki tüm malzemeleri kontrol et.
        for (var pantryItem in pantryItemNames) {
          // Kilerdeki ürün adı, tarifteki malzemeyi İÇERİYOR MU?
          // Örnek: "erpilc tb bonfile", "bonfile" kelimesini içeriyor mu? -> EVET!
          if (pantryItem.contains(cleanRecipeIngredient)) {
            matchCount++;
            break; // Bu malzeme için eşleşme bulundu, diğer kiler ürünlerine bakmaya gerek yok.
          }
        }
      }

      // Kuralımız aynı: Eşleşme sayısı 2 veya daha fazlaysa öner.
      if (matchCount >= 2) {
        suggestedRecipes.add(recipe);
      }
    }

    return suggestedRecipes;
  }
}