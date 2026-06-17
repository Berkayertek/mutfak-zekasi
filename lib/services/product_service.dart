// lib/services/product_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;

class ProductService {
  // Verilen barkod numarasını kullanarak Open Food Facts API'sinden ürün arar.
  Future<String?> getProductNameByBarcode(String barcode) async {
    try {
      // API için URL oluşturuyoruz. ('v0' yerine 'v2' daha güncel bir versiyon olabilir)
      final url = Uri.parse('https://world.openfoodfacts.org/api/v2/product/$barcode.json');
      
      // API'ye GET isteği gönderiyoruz.
      final response = await http.get(url);

      // Eğer istek başarılıysa (status code 200)
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Eğer ürün bulunduysa (status == 1)
        if (data['status'] == 1 && data['product'] != null) {
          // Önce Türkçe ürün adını, yoksa genel ürün adını döndür.
          // Bazen isim boş gelebilir, bu yüzden ?? '' ile boş string'e çeviriyoruz.
          final productName = data['product']['product_name_tr'] ?? data['product']['product_name'] ?? 'Bilinmeyen Ürün';
          return productName.isEmpty ? 'Bilinmeyen Ürün' : productName;
        }
      }
      // Ürün bulunamazsa veya bir hata olursa null döndür.
      return null;
    } catch (e) {
      // Herhangi bir hata durumunda (örn: internet yok)
      print("API Hatası: $e");
      return null;
    }
  }
}