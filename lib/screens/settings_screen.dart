import 'package:flutter/material.dart';

import '../config.dart';

/// Settings / about. Keep it honest: unfinished things are labelled
/// "قريباً" (coming soon), not faked.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        children: [
          const ListTile(
            leading: Icon(Icons.document_scanner_outlined),
            title: Text(AppConfig.appName),
            subtitle: Text(
              'ماسح PDF مجاني — بدون علامة مائية، بدون اشتراك، وبيشتغل بدون إنترنت.',
            ),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('الإصدار'),
            subtitle: Text(AppConfig.versionLabel),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.block_outlined),
            title: const Text('إزالة الإعلانات'),
            subtitle: const Text('قريباً — خيار شراء لمرة واحدة'),
            trailing: Chip(
              label: const Text('قريباً'),
              visualDensity: VisualDensity.compact,
            ),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('هالميزة لسه ما جهزت — جاية بتحديث قادم'),
                ),
              );
            },
          ),
          const ListTile(
            leading: Icon(Icons.language_outlined),
            title: Text('اللغة'),
            subtitle: Text(
              'واجهة التطبيق بالعربي. استخراج النص حالياً للإنجليزي فقط، والعربي بالمرحلة التانية.',
            ),
          ),
          const ListTile(
            leading: Icon(Icons.lock_outline),
            title: Text('الخصوصية'),
            subtitle: Text(
              'مستنداتك محفوظة على جهازك فقط — ما في سيرفر وما في رفع لأي مكان.',
            ),
          ),
        ],
      ),
    );
  }
}
