import 'package:flutter/material.dart';

/// OmniGame 应用根 Widget。
class OmniGameApp extends StatelessWidget {
  const OmniGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OmniGame',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)),
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(
          child: Text(
            'OmniGame v0.1.0',
            style: TextStyle(fontSize: 24),
          ),
        ),
      ),
    );
  }
}
