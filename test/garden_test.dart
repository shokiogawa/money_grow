import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:money_grow/main.dart';
import 'package:flutter/material.dart';
void main() {
  testWidgets('garden renders', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: Garden()));
    await tester.pump();
    expect(find.text('資産を記録する'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
