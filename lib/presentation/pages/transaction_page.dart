import '../../data/models/user_model.dart';
import '../../data/repository/auth_repository.dart';
import '../../data/repository/transaction_repository.dart';
import '../../data/api/auth.dart';
import '../../data/api/transaction.dart';
import '../../core/services/storage.service.dart';
import '../../core/services/network_client.dart';
import '../view/transaction_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import '../../presentation/widgets/transaction_card.dart';
import 'package:go_router/go_router.dart';

class TransactionPage extends StatelessWidget {
  final UserModel? user;
  const TransactionPage({super.key, this.user});

  @override
  Widget build(BuildContext context) {
    final storage = StorageService();
    final client = NetworkClient(storage);
    final authApi = AuthApi(client);
    final trasanctionApi = TransactionApi(client);
    final authRepository = AuthRepository(api: authApi, storage: storage);
    final transactionRepository = TransactionRepository(
      api: trasanctionApi,
      storage: storage,
    );
    return ChangeNotifierProvider(
      create: (_) =>
          TransactionViewmodel(authRepository, transactionRepository)
            ..loadUserAndTransactions(args: user),
      child: _TransactionView(),
    );
  }
}

class _TransactionView extends StatelessWidget {
  const _TransactionView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TransactionViewmodel>();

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
        title: Text('Transaksi'),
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
          context.push('/transactions/add');
        },
        backgroundColor: Color(0xFF80CBC0),
        icon: Icon(Icons.add, color: Colors.white),
        label: Text("Tambah Transaksi", style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (vm.transactions.isEmpty)
              Center(child: Text("No transaction found"))
            else
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: vm.transactions.length,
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
          ],
        ),
      ),
    );
  }
}
