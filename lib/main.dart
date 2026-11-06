import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'controllers/activity_controller.dart';
import 'services/activity_store.dart';
import 'views/home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    FocoNoCampusApp(
      controller: ActivityController(store: LocalActivityStore()),
    ),
  );
}

class FocoNoCampusApp extends StatelessWidget {
  const FocoNoCampusApp({super.key, required this.controller});

  final ActivityController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF24634B),
      brightness: Brightness.light,
    );
    return MaterialApp(
      title: 'Foco no Campus',
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: const Color(0xFFF6F7F2),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF6F7F2),
          surfaceTintColor: Colors.transparent,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          contentPadding: const EdgeInsets.all(18),
        ),
      ),
      home: HomePage(controller: controller),
    );
  }
}
