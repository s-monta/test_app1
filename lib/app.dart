import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      useMaterial3: true,
      colorSchemeSeed: const Color(0xFF6B8E8A),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '家計簿アプリ',
      theme: theme,
      home: const HomeScreen(),
    );
  }
}
