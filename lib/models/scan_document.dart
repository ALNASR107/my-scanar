/// Data model for one scanned document.
///
/// A document is a folder of page images on local disk plus one entry in a
/// JSON index (see StorageService). Everything is offline — no server.
class ScanDocument {
  ScanDocument({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.pages,
  });

  /// Unique id, also used as the on-disk folder name.
  final String id;

  /// User-visible name (renameable).
  String name;

  /// Creation time.
  final DateTime createdAt;

  /// Page image file names, relative to this document's folder, in order.
  List<String> pages;

  int get pageCount => pages.length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'createdAt': createdAt.toIso8601String(),
        'pages': pages,
      };

  factory ScanDocument.fromJson(Map<String, dynamic> json) => ScanDocument(
        id: json['id'] as String,
        name: json['name'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        pages: (json['pages'] as List<dynamic>).cast<String>(),
      );
}
