import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:money_grow/main.dart';
import 'package:flutter/material.dart';
void main() {
  testWidgets('garden renders', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: Garden()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('資産を記録する'), findsOneWidget);
    await tester.tap(find.text('資産を記録する'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AssetDialog), findsOneWidget);
    expect(find.text('記録日'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), '6000000');
    await tester.enterText(find.byType(TextFormField).at(1), '4000000');
    await tester.ensureVisible(find.text('保存'));
    await tester.tap(find.text('保存'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    expect(find.text('¥6,000,000'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
