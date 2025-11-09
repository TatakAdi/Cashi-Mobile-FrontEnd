import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../data/api/budget.dart';
import '../../data/repository/budget_repository.dart';
import '../../core/services/network_client.dart';
import '../../core/services/storage.service.dart';
import '../view/budget_detail_viewmodel.dart';

class BudgetDetailPage extends StatelessWidget {
  final int budgetId;

  const BudgetDetailPage({super.key, required this.budgetId});

  @override
  Widget build(BuildContext context) {
    final storage = StorageService();
    final client = NetworkClient(storage);
    final budgetApi = BudgetApi(client);
    final budgetRepository = BudgetRepository(api: budgetApi, storage: storage);

    return ChangeNotifierProvider(
      create: (_) =>
          BudgetDetailViewmodel(budgetRepository)..fetchBudgetDetail(budgetId),
      child: _BudgetDetailView(budgetId: budgetId),
    );
  }
}

class _BudgetDetailView extends StatelessWidget {
  final int budgetId;

  const _BudgetDetailView({required this.budgetId});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BudgetDetailViewmodel>();

    if (vm.loading) {
      return Scaffold(
        appBar: AppBar(
          title: Text("Detail Budget"),
          backgroundColor: Color(0xFF80CBC4),
        ),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (vm.errorMessage != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text("Error"),
          backgroundColor: Color(0xFF80CBC4),
        ),
        body: Center(child: Text('Error: ${vm.errorMessage}')),
      );
    }

    final budget = vm.budget;
    if (budget == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text("Detail Budget"),
          backgroundColor: Color(0xFF80CBC4),
        ),
        body: Center(child: Text("Budget tidak ditemukan")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Detail Budget"),
        backgroundColor: Color(0xFF80CBC4),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card - Budget Info
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF80CBC4), Color(0xFF4DB6AC)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    budget.budgetName,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.category, color: Colors.white70, size: 16),
                      SizedBox(width: 4),
                      Text(
                        budget.category,
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                      SizedBox(width: 16),
                      Icon(
                        Icons.calendar_today,
                        color: Colors.white70,
                        size: 16,
                      ),
                      SizedBox(width: 4),
                      Text(
                        "${budget.month} ${budget.year}",
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Budget Progress Section
            Padding(
              padding: EdgeInsets.all(16),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Progress Budget",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16),
                      // Progress Bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: vm.usagePercentage / 100,
                          minHeight: 12,
                          backgroundColor: Colors.grey[200],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            vm.isOverLimit
                                ? Colors.red
                                : vm.usagePercentage > 80
                                ? Colors.orange
                                : Color(0xFF80CBC4),
                          ),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "${vm.usagePercentage.toStringAsFixed(1)}% Terpakai",
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                      SizedBox(height: 20),
                      // Amount Info
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Terpakai",
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                "Rp ${NumberFormat('#,###', 'id_ID').format(vm.usedBudget)}",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: vm.isOverLimit
                                      ? Colors.red
                                      : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            height: 40,
                            width: 1,
                            color: Colors.grey[300],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "Limit",
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                "Rp ${NumberFormat('#,###', 'id_ID').format(budget.amountLimit)}",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      Divider(),
                      SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            vm.isOverLimit ? "Melebihi Limit" : "Sisa Budget",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            "Rp ${NumberFormat('#,###', 'id_ID').format(budget.currentAmount)}",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: vm.isOverLimit ? Colors.red : Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Action Buttons Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // TODO: Navigate to edit budget page
                        // context.go('/editBudget/${budget.id}');
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Fitur edit budget belum tersedia"),
                            backgroundColor: Colors.orange,
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Color(0xFF80CBC4),
                        side: BorderSide(color: Color(0xFF80CBC4)),
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: Icon(Icons.edit),
                      label: Text("Edit Budget"),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          _showDeleteConfirmationDialog(context, vm, budgetId),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      icon: Icon(Icons.delete),
                      label: Text("Hapus Budget"),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),

            // Transactions Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Transaksi Terkait",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Color(0xFF80CBC4).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "${budget.transactions.length} Transaksi",
                          style: TextStyle(
                            color: Color(0xFF4DB6AC),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  budget.transactions.isEmpty
                      ? Card(
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(32),
                            child: Center(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.receipt_long_outlined,
                                    size: 48,
                                    color: Colors.grey[400],
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    "Belum ada transaksi",
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: budget.transactions.length,
                          itemBuilder: (context, index) {
                            final transaction = budget.transactions[index];
                            return Card(
                              elevation: 1,
                              margin: EdgeInsets.only(bottom: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                leading: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: Color(0xFF80CBC4).withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.shopping_bag_outlined,
                                    color: Color(0xFF4DB6AC),
                                  ),
                                ),
                                title: Text(
                                  transaction.transactionName,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                subtitle: Text(
                                  DateFormat(
                                    'dd MMM yyyy, HH:mm',
                                  ).format(transaction.transactionDate),
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 13,
                                  ),
                                ),
                                trailing: Text(
                                  "Rp ${NumberFormat('#,###', 'id_ID').format(transaction.amount)}",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
            SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

void _showDeleteConfirmationDialog(
  BuildContext context,
  BudgetDetailViewmodel vm,
  int budgetId,
) {
  // Validasi budgetId
  if (budgetId == 0) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("ID budget tidak valid")));
    return;
  }

  showDialog(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text("Konfirmasi Hapus"),
        content: Text(
          "Apakah Anda yakin ingin menghapus budget '${vm.budget?.budgetName}'? Tindakan ini tidak dapat dibatalkan.",
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
            },
            child: Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();

              // Panggil method delete dari viewmodel
              final success = await vm.deleteBudget(budgetId);

              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Budget berhasil dihapus"),
                    backgroundColor: Colors.green,
                  ),
                );
                // Kembali ke halaman sebelumnya
                Navigator.of(context).pop();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(vm.errorMessage ?? "Gagal menghapus budget"),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text("Hapus"),
          ),
        ],
      );
    },
  );
}
