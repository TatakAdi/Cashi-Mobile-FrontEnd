import 'package:flutter/material.dart';
import '../../data/models/transaction_model.dart';
import '../../data/repository/transaction_repository.dart';

class TransactionDetailViewmodel extends ChangeNotifier {
  final TransactionRepository _transactionRepository;

  TransactionDetailViewmodel(this._transactionRepository);

  bool _loading = false;
  bool get loading => _loading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  TransactionModel? _transaction;
  TransactionModel? get transaction => _transaction;

  Future<void> fetchTransactionDetail(int id) async {
    _loading = true;
    notifyListeners();

    try {
      _transaction = await _transactionRepository.getOneTransaction(id);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteTransaction(int id) async {
    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _transactionRepository.deleteTransaction(id);
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }
}
