import 'package:cashi_finance_app/data/models/user_model.dart';
import 'package:cashi_finance_app/presentation/view/budget_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/storage.service.dart';
import '../../core/services/network_client.dart';
import '../../data/api/auth.dart';
import '../../data/api/budget.dart';
import '../../data/repository/auth_repository.dart';
import '../../data/repository/budget_repository.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/widgets/budget_card.dart';

class BudgetPage extends StatelessWidget {
  final UserModel? user;
  const BudgetPage({super.key, this.user});

  @override
  Widget build(BuildContext context) {
    final storage = StorageService();
    final client = NetworkClient(storage);

    final authApi = AuthApi(client);
    final authRepository = AuthRepository(api: authApi, storage: storage);

    final budgetApi = BudgetApi(client);
    final budgetRepository = BudgetRepository(api: budgetApi, storage: storage);

    return ChangeNotifierProvider(
      create: (_) =>
          BudgetViewmodel(authRepository, budgetRepository)
            ..loadUser(args: user),
      child: _BudgetView(),
    );
  }
}

class _BudgetView extends StatelessWidget {
  const _BudgetView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BudgetViewmodel>();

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
        title: Text('Budget'),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push('/budgets/add');
        },
        backgroundColor: Color(0xFF80CBC0),
        icon: Icon(Icons.add, color: Colors.white),
        label: Text("Tambah Budget", style: TextStyle(color: Colors.white)),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await vm.refresh();
        },
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          physics: AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (vm.budget.isEmpty)
                Center(child: Text("No budget found"))
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: vm.budget.length,
                  itemBuilder: (context, index) {
                    final tx = vm.budget[index];
                    return BudgetCard(
                      id: tx.id,
                      budgetName: tx.budgetName,
                      amountLimit: tx.amountLimit,
                      curentAmount: tx.currentAmount,
                      category: tx.category,
                      month: tx.month,
                      year: tx.year,
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
