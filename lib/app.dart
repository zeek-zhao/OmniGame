import 'package:flutter/material.dart';
import 'package:omni_game/ui/screens/menu_screen.dart';

/// OmniGame 应用根 Widget。
class OmniGameApp extends StatelessWidget {
  const OmniGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OmniGame',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)),
        useMaterial3: true,
      ),
      home: const MenuScreen(),
    );
  }
}
