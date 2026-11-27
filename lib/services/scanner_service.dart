import 'dart:io';

import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';
import 'package:image_picker/image_picker.dart';

/// Acquiring page images: ML Kit document scanner (Android) or gallery import.
class ScannerService {
  ScannerService._();
  static final ScannerService instance = ScannerService._();

  /// True when the ML Kit document scanner can run on this device.
  /// The plugin is Android-only (beta) and needs Google Play services.
  bool get scannerSupported => Platform.isAndroid;

  /// Run the ML Kit document scanner flow.
  ///
  /// Free and fully on-device: automatic capture, edge detection, crop,
  /// rotation, filters and shadow/stain cleanup are done by Google Play
  /// services and handed back to us as finished page images.
  /// Returns an empty list when the user cancels.
  Future<List<String>> scanWithCamera() async {
    if (!scannerSupported) return importFromGallery();
    final options = DocumentScannerOptions(
      documentFormats: const {DocumentFormat.jpeg},
      mode: ScannerMode.full,
      isGalleryImport: true,
      pageLimit: 50,
    );
    final scanner = DocumentScanner(options: options);
    try {
      final result = await scanner.scanDocument();
      return result.images ?? <String>[];
    } finally {
      scanner.close();
    }
  }

  /// Fallback that works everywhere: pick one or more images from the
  /// gallery and treat them as scanned pages.
  Future<List<String>> importFromGallery() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage();
    return picked.map((x) => x.path).toList();
  }
}
