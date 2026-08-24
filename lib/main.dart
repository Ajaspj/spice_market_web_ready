import 'package:flutter/material.dart';

import 'screens/prices_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SpiceMarketWebApp());
}

class SpiceMarketWebApp extends StatelessWidget {
  const SpiceMarketWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Spice Market',
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF356B3D),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7F2),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6FAF78),
          brightness: Brightness.dark,
        ),
      ),
      home: const PricesScreen(),
    );
  }
}
