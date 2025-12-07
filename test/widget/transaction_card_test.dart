import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:cashi_finance_app/presentation/widgets/transaction_card.dart';

void main() {
  testWidgets('TransactionCard menampilkan data dengan benar', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TransactionCard(
            id: 10,
            title: 'Beli Makan',
            amount: 20000,
            date: DateTime(2024),
            category: 'Food',
            type: 'Expenses',
            budget: 'Bulanan',
          ),
        ),
      ),
    );

    expect(find.text('Beli Makan'), findsOneWidget);
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Bulanan'), findsOneWidget);
  });

  testWidgets('TransactionCard navigasi saat tap', (tester) async {
    String? routeResult;

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => Scaffold(
            body: TransactionCard(
              id: 5,
              title: 'Test',
              amount: 10000,
              date: DateTime(2024),
              category: 'Cat',
              type: 'Income',
            ),
          ),
        ),
        GoRoute(
          path: '/transaction/:id',
          builder: (_, __) {
            routeResult = '/transaction/5';
            return const SizedBox.shrink();
          },
        ),
      ],
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.byType(TransactionCard));
    await tester.pumpAndSettle();

    expect(routeResult, '/transaction/5');
  });
}
