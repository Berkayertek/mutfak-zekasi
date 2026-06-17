// lib/services/ai_service.dart (SON VE KESİN HALİ)

import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:mutfak_zekasi/models/recipe.dart';

class AiService {
  // Lütfen API anahtarının doğru olduğundan emin ol.
  static const String _apiKey = "AIzaSyCYFRX4SfgQA7oAq76DQykXIdmkCfxusag";

  final GenerativeModel _model;

  // Standart ve en kararlı model adını kullanıyoruz.
  AiService() : _model = GenerativeModel(model: 'gemini-pro', apiKey: _apiKey);

  Future<String?> transformRecipe(Recipe recipe, String userPrompt) async {
    try {
      final prompt = """
      Aşağıdaki yemek tarifini, kullanıcının isteğine göre dönüştür. 
      Sadece ve sadece yeni tarifin başlığını, yeni malzeme listesini ve yeni yapılış adımlarını, 
      anlaşılır ve temiz bir formatta, Türkçe olarak yaz. 
      Ekstra yorum veya açıklama ekleme.

      Orijinal Tarif:
      Başlık: ${recipe.title}
      Malzemeler: ${recipe.ingredients.join(', ')}
      Adımlar: ${recipe.steps.join(' ')}

      Kullanıcının İsteği: "$userPrompt"

      Yeni Tarif:
      """;

      final response = await _model.generateContent([Content.text(prompt)]);
      
      return response.text;
    } catch (e) {
      // Hatayı daha detaylı görmek için print komutunu koruyalım.
      print("Gemini API Hatası: $e");
      return "Tarif dönüştürülürken bir hata oluştu. Lütfen tekrar deneyin.";
    }
  }
}