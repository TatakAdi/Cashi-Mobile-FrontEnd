import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

import 'package:cashi_finance_app/presentation/pages/transaction_detail_page.dart';
import 'package:cashi_finance_app/presentation/view/transaction_detail_viewmodel.dart';
import 'package:cashi_finance_app/data/models/transaction_model.dart';

// mocks
class MockVM extends Mock implements TransactionDetailViewmodel {}

class MockTransactionModel extends Mock implements TransactionModel {}

void main() {
  Widget makeTestApp(MockVM vm) {
    return ChangeNotifierProvider<TransactionDetailViewmodel>.value(
      value: vm,
      child: MaterialApp(
        home: Scaffold(body: TransactionDetailViewTestWrapper(id: 1)),
      ),
    );
  }

  testWidgets('Loading UI muncul', (tester) async {
    final vm = MockVM();

    when(() => vm.loading).thenReturn(true);
    when(() => vm.errorMessage).thenReturn(null);
    when(() => vm.transaction).thenReturn(null);

    await tester.pumpWidget(makeTestApp(vm));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('Menampilkan error', (tester) async {
    final vm = MockVM();

    when(() => vm.loading).thenReturn(false);
    when(() => vm.errorMessage).thenReturn('Gagal mengambil detail');
    when(() => vm.transaction).thenReturn(null);

    await tester.pumpWidget(makeTestApp(vm));

    expect(find.text('Terjadi Kesalahan'), findsOneWidget);
    expect(find.text('Gagal mengambil detail'), findsOneWidget);
  });

  testWidgets('Menampilkan detail transaksi', (tester) async {
    final vm = MockVM();
    final tx = MockTransactionModel();

    when(() => tx.title).thenReturn("Beli Makan");
    when(() => tx.amount).thenReturn(20000);
    when(() => tx.category).thenReturn("Food");
    when(() => tx.type).thenReturn("Expenses");
    when(() => tx.budget).thenReturn(null);
    when(() => tx.note).thenReturn("Catatan penting");
    when(() => tx.transactionDate).thenReturn(DateTime(2024));

    when(() => vm.loading).thenReturn(false);
    when(() => vm.errorMessage).thenReturn(null);
    when(() => vm.transaction).thenReturn(tx);

    await tester.pumpWidget(makeTestApp(vm));

    expect(find.text("Beli Makan"), findsOneWidget);
    expect(find.text("Detail Transaksi"), findsOneWidget);
    expect(find.text("Food"), findsWidgets);
  });
}
