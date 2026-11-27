import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/scan_document.dart';

/// Local, fully-offline storage.
///
/// Layout inside the app documents directory:
///   scans/index.json            -> metadata for all documents
///   scans/<docId>/page_0.jpg    -> page images, in order
class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  Directory? _baseDir;
  List<ScanDocument> _documents = [];

  List<ScanDocument> get documents => List.unmodifiable(_documents);

  Future<Directory> _base() async {
    if (_baseDir != null) return _baseDir!;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'scans'));
    if (!await dir.exists()) await dir.create(recursive: true);
    _baseDir = dir;
    return dir;
  }

  File _indexFile(Directory base) => File(p.join(base.path, 'index.json'));

  /// Load the JSON index from disk. Safe to call repeatedly.
  Future<List<ScanDocument>> load() async {
    final base = await _base();
    final file = _indexFile(base);
    if (await file.exists()) {
      try {
        final raw = jsonDecode(await file.readAsString()) as List<dynamic>;
        _documents = raw
            .map((e) => ScanDocument.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      } catch (_) {
        _documents = []; // Corrupt index: start clean rather than crash.
      }
    }
    return documents;
  }

  Future<void> _saveIndex() async {
    final base = await _base();
    final data = jsonEncode(_documents.map((d) => d.toJson()).toList());
    await _indexFile(base).writeAsString(data);
  }

  /// Absolute path of a page image of [doc].
  Future<String> pagePath(ScanDocument doc, String pageFileName) async {
    final base = await _base();
    return p.join(base.path, doc.id, pageFileName);
  }

  /// Create a document from a list of source image file paths.
  /// Images are copied into the app's own storage so they survive cache
  /// cleanup of the scanner / gallery temp files.
  Future<ScanDocument> createDocument({
    required String id,
    required String name,
    required List<String> sourceImagePaths,
  }) async {
    final base = await _base();
    final docDir = Directory(p.join(base.path, id));
    await docDir.create(recursive: true);
    final pageNames = <String>[];
    for (var i = 0; i < sourceImagePaths.length; i++) {
      final ext = p.extension(sourceImagePaths[i]).toLowerCase();
      final fileName = 'page_$i${ext.isEmpty ? '.jpg' : ext}';
      await File(sourceImagePaths[i]).copy(p.join(docDir.path, fileName));
      pageNames.add(fileName);
    }
    final doc = ScanDocument(
      id: id,
      name: name,
      createdAt: DateTime.now(),
      pages: pageNames,
    );
    _documents.insert(0, doc);
    await _saveIndex();
    return doc;
  }

  /// Append more pages (from a new scan or gallery import) to [doc].
  Future<void> appendPages(ScanDocument doc, List<String> sourcePaths) async {
    final base = await _base();
    final docDir = Directory(p.join(base.path, doc.id));
    var next = doc.pages.length;
    for (final src in sourcePaths) {
      final ext = p.extension(src).toLowerCase();
      // Timestamp suffix avoids clashing with an existing page index after
      // earlier deletions.
      final fileName =
          'page_${next}_${DateTime.now().millisecondsSinceEpoch}${ext.isEmpty ? '.jpg' : ext}';
      await File(src).copy(p.join(docDir.path, fileName));
      doc.pages.add(fileName);
      next++;
    }
    await _saveIndex();
  }

  Future<void> rename(ScanDocument doc, String newName) async {
    doc.name = newName;
    await _saveIndex();
  }

  Future<void> reorderPages(ScanDocument doc, int oldIndex, int newIndex) async {
    final item = doc.pages.removeAt(oldIndex);
    doc.pages.insert(newIndex, item);
    await _saveIndex();
  }

  Future<void> deletePage(ScanDocument doc, int index) async {
    final base = await _base();
    final file = File(p.join(base.path, doc.id, doc.pages[index]));
    if (await file.exists()) await file.delete();
    doc.pages.removeAt(index);
    await _saveIndex();
  }

  Future<void> deleteDocument(ScanDocument doc) async {
    final base = await _base();
    final dir = Directory(p.join(base.path, doc.id));
    if (await dir.exists()) await dir.delete(recursive: true);
    _documents.removeWhere((d) => d.id == doc.id);
    await _saveIndex();
  }
}
