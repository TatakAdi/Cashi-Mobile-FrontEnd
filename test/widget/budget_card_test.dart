import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:cashi_finance_app/presentation/widgets/budget_card.dart';

void main() {
  testWidgets('BudgetCard menampilkan informasi dengan benar', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BudgetCard(
            id: 1,
            budgetName: 'Budget Makan',
            amountLimit: 500000,
            curentAmount: 250000,
            category: 'Food',
            month: 'Februari',
            year: 2024,
          ),
        ),
      ),
    );

    expect(find.text('Budget Makan'), findsOneWidget);
    expect(find.text('Periode Budget : Februari 2024'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
  });

  testWidgets('BudgetCard melakukan navigasi saat tap', (tester) async {
    String? pushed;

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => Scaffold(
            body: BudgetCard(
              id: 2,
              budgetName: 'Test',
              amountLimit: 1000,
              curentAmount: 500,
              category: 'Food',
              month: 'Jan',
              year: 2024,
            ),
          ),
        ),
        GoRoute(
          path: '/budget/:id',
          builder: (_, __) {
            pushed = '/budget/2';
            return const SizedBox.shrink();
          },
        ),
      ],
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.byType(BudgetCard));
    await tester.pumpAndSettle();

    expect(pushed, isNotNull);
    expect(pushed, '/budget/2');
  });
}
