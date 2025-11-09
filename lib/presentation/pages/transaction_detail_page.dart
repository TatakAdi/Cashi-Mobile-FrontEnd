import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import '../../data/api/transaction.dart';
import '../../data/repository/transaction_repository.dart';
import '../../core/services/network_client.dart';
import '../../core/services/storage.service.dart';
import '../view/transaction_detail_viewmodel.dart';

class TransactionDetailPage extends StatelessWidget {
  final int transactionId;

  const TransactionDetailPage({super.key, required this.transactionId});

  @override
  Widget build(BuildContext context) {
    final storage = StorageService();
    final client = NetworkClient(storage);
    final transactionApi = TransactionApi(client);
    final transactionRepository = TransactionRepository(
      api: transactionApi,
      storage: storage,
    );

    return ChangeNotifierProvider(
      create: (_) =>
          TransactionDetailViewmodel(transactionRepository)
            ..fetchTransactionDetail(transactionId),
      child: _TransactionDetailView(),
    );
  }
}

class _TransactionDetailView extends StatelessWidget {
  const _TransactionDetailView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TransactionDetailViewmodel>();

    if (vm.loading) {
      return Scaffold(
        appBar: AppBar(
          title: Text("Detail Transaski"),
          backgroundColor: Color(0xFF80CBC4),
        ),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (vm.errorMessage != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text("Error detected"),
          backgroundColor: Color(0xFF80CBC4),
          actions: [
            IconButton(
              onPressed: () => context.pop(),
              icon: Icon(Icons.arrow_back),
            ),
          ],
        ),
        body: Center(child: Text('Error: ${vm.errorMessage}')),
      );
    }

    final tx = vm.transaction;
    if (tx == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text("Detail Transaksi"),
          backgroundColor: Color(0xFF80CBC4),
          actions: [
            IconButton(
              onPressed: () => context.pop(),
              icon: Icon(Icons.arrow_back),
            ),
          ],
        ),
        body: Center(child: Text("Transaksi tidak ditemukan")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Detail Transaksi"),
        backgroundColor: Color(0xFF80CBC4),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tx.title,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              DateFormat('dd MMM yyyy - HH:mm').format(tx.transactionDate),
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            Divider(height: 24),
            _infoRow("Total Transaksi", "Rp ${tx.amount.toString()}"),
            _infoRow("Tipe Transaksi", tx.type),
            _infoRow("Kategori Transaksi", tx.category),
            _infoRow("Budget", tx.budget ?? "Tidak terikat budget"),
            _infoRow("Catatan Tambahan", tx.note ?? "Tidak ada catatan"),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Color(0xFF80CBC4),
                    side: BorderSide(color: Color(0xFF80CBC4)),
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: Colors.transparent,
                  ),
                  child: Text("Edit Transaksi"),
                ),
                ElevatedButton(
                  onPressed: () => _showDeleteConfirmationDialog(context, vm),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text("Hapus Transaksi"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

void _showDeleteConfirmationDialog(
  BuildContext context,
  TransactionDetailViewmodel vm,
) {
  final transactionId = vm.transaction?.id;

  if (transactionId == null) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("ID transaksi tidak ditemukan")));
    return;
  }

  showDialog(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text("Konfirmasi Hapus"),
        content: Text(
          "Apakah Anda yakin ingin menghapus transaksi ini? Tindakan ini tidak dapat dibatalkan.",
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
              final success = await vm.deleteTransaction(transactionId);

              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Transaksi berhasil dihapus"),
                    backgroundColor: Colors.green,
                  ),
                );
                context.pop();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      vm.errorMessage ?? "Gagal menghapus transaksi",
                    ),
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

Widget _infoRow(String label, String value) {
  return Padding(
    padding: EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text("$label:", style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(child: Text(value, style: TextStyle(fontSize: 16))),
      ],
    ),
  );
}
