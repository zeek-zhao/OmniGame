import 'package:flutter/material.dart';
import 'package:omni_game/core/theme/theme_controller.dart';
import 'package:omni_game/ui/screens/menu_screen.dart';

/// OmniGame 应用根 Widget。
class OmniGameApp extends StatefulWidget {
  const OmniGameApp({super.key});

  @override
  State<OmniGameApp> createState() => _OmniGameAppState();
}

class _OmniGameAppState extends State<OmniGameApp> {
  late final ThemeController _themeController;

  @override
  void initState() {
    super.initState();
    _themeController = ThemeController()..load();
  }

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _themeController,
      builder: (context, _) {
        return MaterialApp(
          title: 'OmniGame',
          debugShowCheckedModeBanner: false,
          theme: _themeController.theme,
          home: ThemeScope(
            controller: _themeController,
            child: const MenuScreen(),
          ),
        );
      },
    );
  }
}
