import 'dart:async';
import 'dart:developer';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/welcome_screen.dart';

final _appLinks = AppLinks();
StreamSubscription<Uri>? _deepLinkSubscription;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://wgiryuyvfurqispjbhhz.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndnaXJ5dXl2ZnVycWlzcGpiaGh6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg3OTk4NzMsImV4cCI6MjA5NDM3NTg3M30.p6XXBt55_G8oKBmfhEQtiisONe_h9DSvDDk4GS5o-HQ',
  );

  await _handleInitialUri();
  _listenToDeepLinks();

  runApp(const SquatCoachApp());
}

Future<void> _handleInitialUri() async {
  try {
    final initialUri = await _appLinks.getInitialLink();
    if (initialUri != null) {
      await Supabase.instance.client.auth
          .exchangeCodeForSession(initialUri.toString());
    }
  } catch (error, stackTrace) {
    log('Erreur initialUri: $error', stackTrace: stackTrace);
  }
}

void _listenToDeepLinks() {
  _deepLinkSubscription?.cancel();
  _deepLinkSubscription = _appLinks.uriLinkStream.listen(
    (uri) async {
      try {
        await Supabase.instance.client.auth
            .exchangeCodeForSession(uri.toString());
      } catch (error, stackTrace) {
        log('Erreur deep link: $error', stackTrace: stackTrace);
      }
    },
    onError: (error) => log('Erreur flux deep link: $error'),
  );
}

class SquatCoachApp extends StatelessWidget {
  const SquatCoachApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SquatCoach AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor:
            const Color(0xFF0D1117), // Couleur de fond sombre
        primaryColor: const Color(0xFF2267AD), // Bleu principal
        fontFamily: 'Roboto', // Police par défaut
      ),
      home: const WelcomeScreen(),
    );
  }
}
