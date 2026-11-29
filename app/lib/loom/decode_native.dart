import 'package:mobile_scanner/mobile_scanner.dart';

Future<String?> decodePhoto(String path) async {
  final controller = MobileScannerController(autoStart: false);
  try {
    final result = await controller.analyzeImage(
      path,
      formats: [BarcodeFormat.qrCode],
    );
    return result?.barcodes.firstOrNull?.rawValue;
  } finally {
    await controller.dispose();
  }
}
