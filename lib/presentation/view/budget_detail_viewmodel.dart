import 'package:flutter/material.dart';
import '../../data/models/budget_model.dart';
import '../../data/repository/budget_repository.dart';

class BudgetDetailViewmodel extends ChangeNotifier {
  final BudgetRepository _budgetRepository;

  BudgetDetailViewmodel(this._budgetRepository);

  bool _loading = false;
  bool get loading => _loading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  BudgetModel? _budget;
  BudgetModel? get budget => _budget;

  Future<void> fetchBudgetDetail(int id) async {
    _loading = true;
    notifyListeners();

    try {
      _budget = await _budgetRepository.getOneBudget(id);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // Hitung persentase penggunaan budget
  double get usagePercentage {
    if (_budget == null || _budget!.amountLimit == 0) return 0;
    return (_budget!.currentAmount / _budget!.amountLimit) * 100;
  }

  // Cek apakah budget sudah melebihi limit
  bool get isOverLimit {
    if (_budget == null) return false;
    return _budget!.currentAmount > _budget!.amountLimit;
  }

  // Sisa budget
  double get usedBudget {
    if (_budget == null) return 0;
    return _budget!.amountLimit - _budget!.currentAmount;
  }

  Future<bool> deleteBudget(int id) async {
    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _budgetRepository.deleteBudget(id);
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
