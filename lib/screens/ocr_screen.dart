import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/ocr_service.dart';

/// OCR result screen — Latin script (English) only.
///
/// Arabic OCR is phase 2 and is deliberately NOT promised here; the note
/// under the title says exactly that.
class OcrScreen extends StatefulWidget {
  const OcrScreen({super.key, required this.imagePath});

  final String imagePath;

  @override
  State<OcrScreen> createState() => _OcrScreenState();
}

class _OcrScreenState extends State<OcrScreen> {
  String? _text;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    try {
      final text = await OcrService.instance.recognizeLatinText(widget.imagePath);
      if (!mounted) return;
      setState(() {
        _text = text;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('استخراج النص'),
        actions: [
          if (_text != null && _text!.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.copy_outlined),
              tooltip: 'نسخ النص',
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: _text!));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('اننسخ النص')),
                  );
                }
              },
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'التعرف على النص الإنجليزي (واللغات اللاتينية) — على الجهاز، بدون إنترنت.',
            ),
            const SizedBox(height: 4),
            Text(
              'ملاحظة: التعرف على النص العربي جاي بالمرحلة التانية.',
              style: TextStyle(color: Theme.of(context).colorScheme.secondary),
            ),
            const Divider(height: 32),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Text('صار خطأ: $_error'));
    if (_text == null || _text!.trim().isEmpty) {
      return const Center(child: Text('ما تم العثور على نص بهالصفحة'));
    }
    return SingleChildScrollView(
      child: SelectableText(_text!, textDirection: TextDirection.ltr),
    );
  }
}
