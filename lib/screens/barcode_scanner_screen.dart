// lib/screens/barcode_scanner_screen.dart

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  late List<CameraDescription> _cameras;
  CameraController? _controller;
  final BarcodeScanner _barcodeScanner = BarcodeScanner();
  bool _isScannerBusy = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  // --- BU FONKSİYON HATA AYIKLAMA İÇİN GÜNCELLENDİ ---
  Future<void> _initializeCamera() async {
    try {
      print("--- Kamera Başlatılıyor ---");
      _cameras = await availableCameras();
      print("Bulunan kameralar: ${_cameras.length} adet");

      // Bulunan her kameranın adını ve lens yönünü yazdır.
      for (var camera in _cameras) {
        print("-> Kamera Adı: ${camera.name}, Lens Yönü: ${camera.lensDirection}");
      }

      // Eğer hiç kamera bulunamazsa, hata ver ve işlemi durdur.
      if (_cameras.isEmpty) {
        print("HATA: Sistemde hiç kamera bulunamadı!");
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Hiç kamera bulunamadı.")),
          );
        }
        return;
      }

      print("Kamera [0] seçiliyor: ${_cameras[0].name}");
      _controller = CameraController(_cameras[0], ResolutionPreset.high);
      await _controller!.initialize();
      print("Kamera başarıyla başlatıldı.");

      if (!mounted) return;
      
      _controller!.startImageStream((image) {
        if (_isScannerBusy) return;
        _isScannerBusy = true;
        _scanBarcode(image);
      });

      // Ekranda kamera önizlemesini göstermek için state'i güncelle.
      setState(() {});
    } catch (e) {
      // Eğer kamera başlatılırken bir hata olursa, onu terminale yazdır.
      print("KAMERA BAŞLATILIRKEN BİR HATA OLUŞTU: $e");
      if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Kamera başlatılamadı: $e")),
          );
        }
    }
  }

  Future<void> _scanBarcode(CameraImage image) async {
    // Görüntüyü ML Kit'in anlayacağı formata çeviriyoruz.
    final InputImage inputImage = InputImage.fromBytes(
      bytes: image.planes.first.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: InputImageRotation.rotation0deg,
        format: InputImageFormat.nv21,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );

    final List<Barcode> barcodes = await _barcodeScanner.processImage(inputImage);

    // Eğer bir veya daha fazla barkod bulunursa...
    if (barcodes.isNotEmpty) {
      final String barcodeValue = barcodes.first.rawValue ?? "Barkod okunamadı";
      
      // ...ve ekran hala aktifse, sonucu bir önceki ekrana döndür ve bu ekranı kapat.
      if (mounted) {
        Navigator.of(context).pop(barcodeValue);
      }
    }
    
    // Bir sonraki frame'i işlemek için tarayıcıyı tekrar serbest bırak.
    _isScannerBusy = false;
  }

  // Widget ağaçtan kaldırıldığında kaynakları serbest bırak.
  @override
  void dispose() {
    _controller?.stopImageStream();
    _controller?.dispose();
    _barcodeScanner.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Kamera yüklenirken veya bir hata oluştuğunda yüklenme animasyonu göster.
    if (_controller == null || !_controller!.value.isInitialized) {
      return Scaffold(
        appBar: AppBar(title: Text("Barkod Okut")),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Kamera hazır olduğunda önizlemeyi göster.
    return Scaffold(
      appBar: AppBar(title: const Text("Barkod Okut")),
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(_controller!),
          // İleride buraya tarama animasyonu veya bir kutu eklenebilir.
        ],
      ),
    );
  }
}