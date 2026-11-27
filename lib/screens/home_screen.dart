import 'dart:io';

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/scan_document.dart';
import '../services/scanner_service.dart';
import '../services/storage_service.dart';
import '../widgets/ad_banner.dart';
import 'document_screen.dart';
import 'settings_screen.dart';

/// Home: list of saved scans + search + the big scan action.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = StorageService.instance;
  final _scanner = ScannerService.instance;
  List<ScanDocument> _docs = [];
  String _query = '';
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final docs = await _storage.load();
    if (!mounted) return;
    setState(() {
      _docs = docs;
      _loading = false;
    });
  }

  String _defaultName() {
    final n = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return 'مسح ${n.year}-${two(n.month)}-${two(n.day)} ${two(n.hour)}${two(n.minute)}';
  }

  String _formatDate(DateTime d) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${d.year}/${two(d.month)}/${two(d.day)} — ${two(d.hour)}:${two(d.minute)}';
  }

  Future<void> _startScan({required bool camera}) async {
    setState(() => _busy = true);
    try {
      final paths = camera
          ? await _scanner.scanWithCamera()
          : await _scanner.importFromGallery();
      if (paths.isEmpty || !mounted) return;
      final doc = await _storage.createDocument(
        id: const Uuid().v4(),
        name: _defaultName(),
        sourceImagePaths: paths,
      );
      await _refresh();
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => DocumentScreen(document: doc)),
      );
      _refresh();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('صار خطأ أثناء المسح: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showScanOptions() {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.document_scanner_outlined),
              title: const Text('مسح بالكاميرا'),
              subtitle: const Text('اكتشاف تلقائي للحواف وتحسين الصورة'),
              onTap: () {
                Navigator.pop(sheetContext);
                _startScan(camera: true);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('استيراد من المعرض'),
              subtitle: const Text('اختر صوراً جاهزة وحوّلها لمستند'),
              onTap: () {
                Navigator.pop(sheetContext);
                _startScan(camera: false);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _query.trim().isEmpty
        ? _docs
        : _docs
            .where((d) => d.name.toLowerCase().contains(_query.toLowerCase()))
            .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Scanar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'الإعدادات',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'ابحث بالاسم…',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(child: _buildBody(filtered)),
          const AdBanner(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _busy ? null : _showScanOptions,
        icon: _busy
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.document_scanner),
        label: const Text('مسح جديد'),
      ),
    );
  }

  Widget _buildBody(List<ScanDocument> filtered) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_docs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.document_scanner_outlined,
                  size: 72, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16),
              const Text(
                'ما في مستندات بعد',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'صوّر أي ورقة أو فاتورة أو محاضرة وحوّلها لـ PDF نظيف —\nبدون علامة مائية وبدون اشتراك.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    if (filtered.isEmpty) {
      return const Center(child: Text('ما في نتائج مطابقة لبحثك'));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
      itemCount: filtered.length,
      itemBuilder: (context, i) => _DocTile(
        doc: filtered[i],
        dateLabel: _formatDate(filtered[i].createdAt),
        onTap: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => DocumentScreen(document: filtered[i]),
            ),
          );
          _refresh();
        },
      ),
    );
  }
}

class _DocTile extends StatelessWidget {
  const _DocTile({
    required this.doc,
    required this.dateLabel,
    required this.onTap,
  });

  final ScanDocument doc;
  final String dateLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: FutureBuilder<String>(
          future: doc.pages.isEmpty
              ? Future.value('')
              : StorageService.instance.pagePath(doc, doc.pages.first),
          builder: (context, snap) {
            if (!snap.hasData || snap.data!.isEmpty) {
              return const Icon(Icons.description_outlined, size: 36);
            }
            final file = File(snap.data!);
            return ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.file(
                file,
                width: 48,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.broken_image_outlined, size: 36),
              ),
            );
          },
        ),
        title: Text(doc.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('$dateLabel • ${doc.pageCount} صفحة'),
        trailing: const Icon(Icons.chevron_left),
      ),
    );
  }
}
