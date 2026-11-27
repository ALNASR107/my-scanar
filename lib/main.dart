import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'config.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Ads use Google TEST ids in v0.1 (see config.dart). Init must never
  // block or crash app startup, hence the guarded fire-and-forget call.
  try {
    await MobileAds.instance.initialize();
  } catch (_) {
    // No Play services / no ads SDK available: the app works without ads.
  }
  runApp(const MyScanarApp());
}

/// My Scanar — free PDF scanner, Arabic-first, fully offline.
class MyScanarApp extends StatelessWidget {
  const MyScanarApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF00695C), // deep teal / green branding
      brightness: Brightness.light,
    );
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      // Arabic-first: ar locale gives an RTL layout out of the box.
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: scheme,
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
