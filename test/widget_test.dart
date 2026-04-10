import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:test_app1/main.dart';

void main() {
  testWidgets('home screen is shown and shared counter updates from two buttons', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('家計簿をはじめましょう'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, '収入を記録'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, '支出を記録'), findsOneWidget);
    expect(find.text('共有カウンター: 0回'), findsOneWidget);

    final Finder incomeButton = find.widgetWithText(FilledButton, '収入を記録');
    final Finder expenseButton = find.widgetWithText(FilledButton, '支出を記録');

    await tester.tap(incomeButton);
    await tester.pumpAndSettle();
    expect(find.text('共有カウンター: 1回'), findsOneWidget);

    await tester.tap(expenseButton);
    await tester.pumpAndSettle();
    expect(find.text('共有カウンター: 2回'), findsOneWidget);
  });
}
