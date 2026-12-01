import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_grow/app.dart';
import 'package:money_grow/features/assets/application/asset_controller.dart';
import 'package:money_grow/features/assets/data/asset_repository.dart';
import 'package:money_grow/features/assets/presentation/asset_entry_page.dart';
import 'package:flutter/material.dart';
void main() {
  testWidgets('garden renders', (tester) async {
    final db=AssetRepository(NativeDatabase.memory());
    addTearDown(db.close);
    await db.load();
    await tester.pumpWidget(ProviderScope(overrides:[assetRepositoryProvider.overrideWithValue(db)],child:const MoneyGrowApp()));
    await tester.pump();
    await tester.runAsync(() async { await Future<void>.delayed(const Duration(milliseconds: 100)); });
    await tester.pump();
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
    await tester.runAsync(() async { await Future<void>.delayed(const Duration(milliseconds: 100)); });
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    expect(find.text('¥6,000,000'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
