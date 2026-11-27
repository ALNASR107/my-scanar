import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../models/scan_document.dart';
import '../services/pdf_service.dart';
import '../services/scanner_service.dart';
import '../services/storage_service.dart';
import 'ocr_screen.dart';

/// Document detail / page manager:
/// rename, reorder pages, delete pages, add pages, export & share PDF.
class DocumentScreen extends StatefulWidget {
  const DocumentScreen({super.key, required this.document});

  final ScanDocument document;

  @override
  State<DocumentScreen> createState() => _DocumentScreenState();
}

class _DocumentScreenState extends State<DocumentScreen> {
  final _storage = StorageService.instance;
  final _scanner = ScannerService.instance;
  bool _busy = false;

  ScanDocument get doc => widget.document;

  Future<String> _path(String pageName) => _storage.pagePath(doc, pageName);

  Future<void> _rename() async {
    final controller = TextEditingController(text: doc.name);
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('إعادة تسمية المستند'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'الاسم'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    if (newName != null && newName.isNotEmpty) {
      await _storage.rename(doc, newName);
      setState(() {});
    }
  }

  Future<void> _addPages({required bool camera}) async {
    setState(() => _busy = true);
    try {
      final paths = camera
          ? await _scanner.scanWithCamera()
          : await _scanner.importFromGallery();
      if (paths.isNotEmpty) {
        await _storage.appendPages(doc, paths);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportPdf() async {
    setState(() => _busy = true);
    try {
      await PdfService.instance.sharePdf(doc);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل إنشاء PDF: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _shareImages() async {
    final files = <XFile>[];
    for (final page in doc.pages) {
      files.add(XFile(await _path(page)));
    }
    if (files.isNotEmpty) {
      await Share.shareXFiles(files, subject: doc.name);
    }
  }

  Future<void> _deleteDocument() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('حذف المستند؟'),
        content: Text('رح ينحذف "${doc.name}" وكل صفحاته نهائياً.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _storage.deleteDocument(doc);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(doc.name, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'إعادة تسمية',
            onPressed: _rename,
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              switch (v) {
                case 'share_images':
                  _shareImages();
                case 'delete':
                  _deleteDocument();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'share_images',
                child: Text('مشاركة الصور'),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text('حذف المستند'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: doc.pages.isEmpty
                ? const Center(child: Text('ما في صفحات — أضف صفحة من تحت'))
                : ReorderableListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                    itemCount: doc.pages.length,
                    onReorder: (oldIndex, newIndex) async {
                      if (newIndex > oldIndex) newIndex -= 1;
                      await _storage.reorderPages(doc, oldIndex, newIndex);
                      setState(() {});
                    },
                    itemBuilder: (context, i) {
                      final pageName = doc.pages[i];
                      return Card(
                        key: ValueKey(pageName),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          children: [
                            FutureBuilder<String>(
                              future: _path(pageName),
                              builder: (context, snap) {
                                if (!snap.hasData) {
                                  return const SizedBox(
                                    height: 180,
                                    child: Center(
                                        child: CircularProgressIndicator()),
                                  );
                                }
                                return Image.file(
                                  File(snap.data!),
                                  height: 260,
                                  width: double.infinity,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const SizedBox(
                                    height: 180,
                                    child: Icon(Icons.broken_image_outlined,
                                        size: 48),
                                  ),
                                );
                              },
                            ),
                            Row(
                              children: [
                                const SizedBox(width: 12),
                                Text('صفحة ${i + 1}'),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(Icons.text_snippet_outlined),
                                  tooltip: 'استخراج النص (إنجليزي)',
                                  onPressed: () async {
                                    final path = await _path(pageName);
                                    if (!context.mounted) return;
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            OcrScreen(imagePath: path),
                                      ),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  tooltip: 'حذف الصفحة',
                                  onPressed: () async {
                                    await _storage.deletePage(doc, i);
                                    setState(() {});
                                  },
                                ),
                                const Icon(Icons.drag_handle),
                                const SizedBox(width: 8),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed:
                          _busy ? null : () => _addPages(camera: true),
                      icon: const Icon(Icons.add_a_photo_outlined),
                      label: const Text('أضف صفحة'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _busy || doc.pages.isEmpty ? null : _exportPdf,
                      icon: _busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.picture_as_pdf_outlined),
                      label: const Text('تصدير PDF'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
