import 'dart:io';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/scan_document.dart';
import 'storage_service.dart';

/// Multi-page PDF generation from page images.
///
/// Product promise: NO watermark, ever.
class PdfService {
  PdfService._();
  static final PdfService instance = PdfService._();

  Future<Uint8List> buildPdfBytes(ScanDocument doc) async {
    final pdf = pw.Document(title: doc.name, author: 'My Scanar');
    for (final pageName in doc.pages) {
      final path = await StorageService.instance.pagePath(doc, pageName);
      final bytes = await File(path).readAsBytes();
      final image = pw.MemoryImage(bytes);
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Center(
            child: pw.Image(image, fit: pw.BoxFit.contain),
          ),
        ),
      );
    }
    return pdf.save();
  }

  /// Open the system print / save / share sheet for the generated PDF.
  Future<void> sharePdf(ScanDocument doc) async {
    final bytes = await buildPdfBytes(doc);
    await Printing.sharePdf(bytes: bytes, filename: '${doc.name}.pdf');
  }

  /// Full print-preview screen data (used by the preview route if needed).
  Future<void> previewPdf(ScanDocument doc) async {
    await Printing.layoutPdf(
      name: doc.name,
      onLayout: (_) async => buildPdfBytes(doc),
    );
  }
}
