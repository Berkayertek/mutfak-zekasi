// lib/screens/pantry_screen.dart (TAM VE GÜNCEL HALİ)

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mutfak_zekasi/models/pantry_item.dart';
import 'package:mutfak_zekasi/services/pantry_service.dart';
import 'package:mutfak_zekasi/screens/barcode_scanner_screen.dart';
import 'package:mutfak_zekasi/services/product_service.dart';

class PantryScreen extends StatefulWidget {
  const PantryScreen({Key? key}) : super(key: key);

  @override
  State<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends State<PantryScreen> {
  final PantryService _pantryService = PantryService();
  final ProductService _productService = ProductService();
  final TextEditingController _itemController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  final TextRecognizer _textRecognizer = TextRecognizer();

  // --- GÜÇLENDİRİLMİŞ FİŞ AYRIŞTIRMA MANTIĞI ---
  List<String> _parseReceiptText(String text) {
    final List<String> potentialItems = [];
    final List<String> lines = text.split('\n');
    
    const List<String> junkKeywords = [
      'KDV', 'TOPLAM', 'TARIH', 'SAAT', 'FIŞ', 'MÜŞTERI', 'KART', 'NUMARASI',
      'MARKET', 'GIDA', 'SAN', 'TIC', 'A.Ş', 'TEL', 'NO', 'VD', 'V D', 'V.D',
      'NAKIT', 'KREDI', 'www', '.com', 'İRSALIYE', 'TEŞEKKÜR', 'EDERİZ',
      'ADRES', 'YOK', 'BİLGİ', 'FATURA', 'VAKFI', 'ÜRÜN', 'FİYAT', 'ARA'
    ];

    for (final line in lines) {
      String cleanLine = line.trim();
      
      if (cleanLine.length < 3 || cleanLine.contains('>>') || cleanLine.contains('<<')) {
        continue;
      }
      
      bool isJunk = junkKeywords.any((keyword) => cleanLine.toUpperCase().contains(keyword));
      if (isJunk) {
        continue;
      }

      final RegExp numbersAndSymbols = RegExp(r'^[\d.,\s*%/]+$');
      if (numbersAndSymbols.hasMatch(cleanLine)) {
        continue;
      }

      cleanLine = cleanLine.replaceAll(RegExp(r'^\*|%\d+\s*'), '').trim();
      cleanLine = cleanLine.replaceAll(RegExp(r'\s+\*?\d+[,.]\d+$'), '').trim();
      cleanLine = cleanLine.replaceAll(RegExp(r'^\d+\s+[xX]\s+\d+[,.]\d+\s*'), '').trim();

      if (cleanLine.length > 2 && !potentialItems.contains(cleanLine)) {
        potentialItems.add(cleanLine);
      }
    }
    return potentialItems;
  }

  // --- KULLANICI ONAY DİYALOGU ---
  void _showParsedItemsDialog(BuildContext dialogContext, List<String> items) {
    if (!mounted) return;
    if (items.isEmpty) {
      ScaffoldMessenger.of(dialogContext).showSnackBar(
        const SnackBar(content: Text("Fişten okunabilen ürün bulunamadı.")),
      );
      return;
    }
    final List<bool> selectedItems = List<bool>.filled(items.length, true);
    showDialog(
      context: dialogContext,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Bulunan Ürünler"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(items.length, (index) {
                    return CheckboxListTile(
                      title: Text(items[index]),
                      value: selectedItems[index],
                      onChanged: (bool? value) {
                        setState(() {
                          selectedItems[index] = value!;
                        });
                      },
                    );
                  }),
                ),
              ),
              actions: [
                TextButton(child: const Text("İptal"), onPressed: () => Navigator.of(context).pop()),
                ElevatedButton(
                  child: const Text("Seçilenleri Ekle"),
                  onPressed: () {
                    int addedCount = 0;
                    for (int i = 0; i < items.length; i++) {
                      if (selectedItems[i]) {
                        _pantryService.addItemToPantry(items[i]);
                        addedCount++;
                      }
                    }
                    Navigator.of(context).pop();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("$addedCount ürün kilere eklendi!")),
                      );
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  // --- GÜNCELLENMİŞ OCR SÜRECİ ---
  void _pickImageAndProcess() async {
    final BuildContext currentContext = context;
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (pickedFile == null || !mounted) return;

      ScaffoldMessenger.of(currentContext).showSnackBar(const SnackBar(content: Text("Fiş okunuyor...")));
      
      final inputImage = InputImage.fromFilePath(pickedFile.path);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);

      if (!mounted) return;
      ScaffoldMessenger.of(currentContext).hideCurrentSnackBar();
      
      final List<String> parsedItems = _parseReceiptText(recognizedText.text);
      
      await Future.delayed(Duration.zero);
      _showParsedItemsDialog(currentContext, parsedItems);

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(currentContext).hideCurrentSnackBar();
      ScaffoldMessenger.of(currentContext).showSnackBar(SnackBar(content: Text("Fiş okunurken bir hata oluştu: $e")));
    }
  }
  
  // --- DİĞER FONKSİYONLAR (DEĞİŞİKLİK YOK) ---
  void _scanBarcodeAndAdd() async {
    final barcodeValue = await Navigator.push<String>(context, MaterialPageRoute(builder: (context) => const BarcodeScannerScreen()));
    if (barcodeValue != null && barcodeValue.isNotEmpty) _processBarcode(barcodeValue);
  }

  Future<void> _processBarcode(String barcode) async {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Ürün bilgisi aranıyor...")));
    final productName = await _productService.getProductNameByBarcode(barcode);
    if (mounted) ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (productName != null && mounted) {
      await _pantryService.addItemToPantry(productName);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("✅ $productName kilere eklendi!")));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("❌ Bu barkoda ait ürün bulunamadı.")));
    }
  }

  void _showAddItemDialog() {
    showDialog(context: context, builder: (context) => AlertDialog(title: const Text("Yeni Malzeme Ekle"), content: TextField(controller: _itemController, autofocus: true, decoration: const InputDecoration(hintText: "Malzeme adı...")), actions: [TextButton(child: const Text("İptal"), onPressed: () { _itemController.clear(); Navigator.pop(context); }), ElevatedButton(child: const Text("Ekle"), onPressed: () { if (_itemController.text.isNotEmpty) { _pantryService.addItemToPantry(_itemController.text); _itemController.clear(); Navigator.pop(context); } })]));
  }

  @override
  void dispose() {
    _textRecognizer.close();
    super.dispose();
  }

  // --- BUILD METODU (TAM VE EKSİKSİZ) ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kilerim"),
        actions: [
          IconButton(icon: const Icon(Icons.receipt_long), tooltip: "Fiş Tara", onPressed: _pickImageAndProcess),
          IconButton(icon: const Icon(Icons.qr_code_scanner), tooltip: "Barkod Okut", onPressed: _scanBarcodeAndAdd),
        ],
      ),
      body: StreamBuilder<List<PantryItem>>(
        stream: _pantryService.getPantryItems(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Kilerinizde hiç malzeme yok."));
          }
          final items = snapshot.data!;
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                title: Text(item.name),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _pantryService.deleteItemFromPantry(item.id),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddItemDialog,
        child: const Icon(Icons.add),
        tooltip: "Malzeme Ekle",
      ),
    );
  }
}