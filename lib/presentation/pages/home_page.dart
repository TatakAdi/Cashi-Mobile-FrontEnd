import 'package:cashi_finance_app/presentation/widgets/transaction_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/repository/auth_repository.dart';
import '../../data/models/user_model.dart';
import '../../data/api/auth.dart';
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
    final api = AuthApi(client);
    final authRepository = AuthRepository(api: api, storage: storage);

    return ChangeNotifierProvider(
      create: (_) => HomeViewmodel(authRepository)..loadUser(args: user),
      child: _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewmodel>();

    if (vm.loading) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (vm.errorMessage != null) {
      return Scaffold(body: Center(child: Text('Error: ${vm.errorMessage}')));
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
      body: Column(
        children: [
          TransactionCard(
            title: "Mi Ayam",
            amount: 20000,
            date: DateTime.now(),
            category: "Makanan",
            type: "Income",
          ),
        ],
      ),
    );
  }
}
