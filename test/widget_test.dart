import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omni_game/app.dart';

void main() {
  testWidgets('should_render_app_without_crash', (WidgetTester tester) async {
    await tester.pumpWidget(const OmniGameApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
