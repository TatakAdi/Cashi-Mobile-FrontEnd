import 'package:cashi_finance_app/data/repository/transaction_repository.dart';
import 'package:cashi_finance_app/presentation/widgets/transaction_card.dart';
import '../widgets/budget_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/repository/auth_repository.dart';
import '../../data/repository/budget_repository.dart';
import '../../data/models/user_model.dart';
import '../../data/api/auth.dart';
import '../../data/api/transaction.dart';
import '../../data/api/budget.dart';
import '../../core/services/network_client.dart';
import '../../core/services/storage.service.dart';
import '../view/home_viewmodel.dart';

class HomePage extends StatelessWidget {
  final UserModel? user;
  const HomePage({super.key, this.user});

  @override
  Widget build(BuildContext context) {
    final storage = StorageService();
    final client = NetworkClient(storage);
    final authApi = AuthApi(client);
    final trasanctionApi = TransactionApi(client);
    final budgetApi = BudgetApi(client);
    final authRepository = AuthRepository(api: authApi, storage: storage);
    final transactionRepository = TransactionRepository(
      api: trasanctionApi,
      storage: storage,
    );
    final budgetRepository = BudgetRepository(api: budgetApi, storage: storage);

    return ChangeNotifierProvider(
      create: (_) =>
          HomeViewmodel(authRepository, transactionRepository, budgetRepository)
            ..loadBudgetAndTransactions(args: user),
      child: _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewmodel>();

    if (vm.sessionExpired) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/login');
      });
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (vm.loading) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Loading...'),
          backgroundColor: Color(0xFF80CBC4),
        ),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (vm.errorMessage != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Error detected'),
          backgroundColor: Color(0xFF80CBC4),
          actions: [
            IconButton(
              onPressed: () async {
                await vm.logout();
                if (context.mounted) {
                  context.go('/login');
                }
              },
              icon: Icon(Icons.logout),
            ),
          ],
        ),
        body: Center(child: Text('Error: ${vm.errorMessage}')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, ${vm.user?.name ?? 'User'}'),
        backgroundColor: Color(0xFF80CBC4),
        actions: [
          IconButton(
            onPressed: () async {
              await vm.logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
            icon: Icon(Icons.logout),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Transaksi",
              style: TextStyle(fontSize: 15.0, color: Color(0xFF6B7280)),
            ),
            SizedBox(height: 8),
            if (vm.transactions.isEmpty)
              Center(child: Text("No transaction found"))
            else
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: vm.transactions.length > 2
                    ? 2
                    : vm.transactions.length,
                itemBuilder: (context, index) {
                  final tx = vm.transactions[index];
                  return TransactionCard(
                    id: tx.id,
                    title: tx.title,
                    amount: tx.amount,
                    date: tx.transactionDate,
                    type: tx.type,
                    category: tx.category,
                    budget: tx.budget,
                  );
                },
              ),
            SizedBox(height: 12),
            if (vm.transactions.isNotEmpty)
              Center(
                child: TextButton(
                  onPressed: () => context.go('/transactions'),
                  child: Text(
                    "Tampilkan Lebih Banyak",
                    style: TextStyle(color: Color(0xFF80CBC0)),
                  ),
                ),
              ),
            Divider(thickness: 2),
            SizedBox(height: 5),
            Text(
              "Budget",
              style: TextStyle(fontSize: 15.0, color: Color(0xFF6B7280)),
            ),
            SizedBox(height: 8),
            if (vm.budgets.isEmpty)
              Center(child: Text("No budgets found"))
            else
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: vm.budgets.length > 2 ? 2 : vm.budgets.length,
                itemBuilder: (context, index) {
                  final tx = vm.budgets[index];
                  return BudgetCard(
                    id: tx.id,
                    category: tx.category,
                    budgetName: tx.budgetName,
                    amountLimit: tx.amountLimit,
                    curentAmount: tx.currentAmount,
                    month: tx.month,
                    year: tx.year,
                  );
                },
              ),
            SizedBox(height: 12),
            if (vm.budgets.isNotEmpty)
              Center(
                child: TextButton(
                  onPressed: () => context.go('/budgets'),
                  child: Text(
                    "Tampilkan Lebih Banyak",
                    style: TextStyle(color: Color(0xFF80CBC0)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
