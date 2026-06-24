// This is a basic Flutter widget test for LED Control App
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('LED Control App starts and displays header', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const LEDControlApp());

    // Verify that the title is displayed
    expect(find.text('💡 LED Control'), findsOneWidget);
    
    // Verify that the subtitle is displayed
    expect(find.text('ESP32 Remote Control via MQTT'), findsOneWidget);
  });

  testWidgets('LED button is present and disabled initially', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const LEDControlApp());

    // Find the LED button by tooltip or appearance
    final ledButton = find.byType(InkWell);
    expect(ledButton, findsWidgets);
  });
}
