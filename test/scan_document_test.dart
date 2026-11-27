import 'package:flutter_test/flutter_test.dart';
import 'package:my_scanar/models/scan_document.dart';

void main() {
  test('ScanDocument JSON round-trip preserves fields', () {
    final doc = ScanDocument(
      id: 'abc-123',
      name: 'فاتورة',
      createdAt: DateTime(2026, 11, 28, 10, 30),
      pages: const ['page_0.jpg', 'page_1.jpg'],
    );

    final restored = ScanDocument.fromJson(doc.toJson());

    expect(restored.id, doc.id);
    expect(restored.name, doc.name);
    expect(restored.createdAt, doc.createdAt);
    expect(restored.pages, doc.pages);
    expect(restored.pageCount, 2);
  });
}
