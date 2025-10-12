import 'package:drift/drift.dart';
import '../local_database.dart';
import '../tables/transaction.dart';

part 'transaction_dao.g.dart';

@DriftAccessor(tables: [Transactions])
class TransactionDao extends DatabaseAccessor<LocalDatabase>
    with _$TransactionDaoMixin {
  TransactionDao(super.db);

  // Ambil semua transaksi
  Future<List<Transaction>> getAllTransactions() => select(transactions).get();

  // Stream untuk memantau perubahan data
  Stream<List<Transaction>> watchAllTransactions() =>
      select(transactions).watch();

  // Insert transaksi baru
  Future<int> insertTransaction(TransactionsCompanion entry) =>
      into(transactions).insert(entry);

  // Update transaksi
  Future<bool> updateTransaction(TransactionsCompanion entry) =>
      update(transactions).replace(entry);

  // Hapus transaksi berdasarkan ID
  Future<int> deleteTransaction(int id) =>
      (delete(transactions)..where((t) => t.id.equals(id))).go();

  // Ambil transaksi yang belum disinkronisasi
  Future<List<Transaction>> getUnsyncedTransactions() =>
      (select(transactions)..where((t) => t.isSynced.equals(false))).get();
}
