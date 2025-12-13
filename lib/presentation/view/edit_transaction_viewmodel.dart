import 'package:flutter/material.dart';
import 'package:cashi_finance_app/data/repository/transaction_repository.dart';
import 'package:cashi_finance_app/data/repository/budget_repository.dart';
import 'package:cashi_finance_app/core/services/network_client.dart';
import 'package:cashi_finance_app/core/services/storage.service.dart';
import 'package:cashi_finance_app/data/api/transaction.dart';
import 'package:cashi_finance_app/data/api/budget.dart';
import 'package:cashi_finance_app/data/models/category_model.dart';
import 'package:cashi_finance_app/data/models/budget_model.dart';
import 'package:cashi_finance_app/data/models/transaction_model.dart';

class EditTransactionViewModel extends ChangeNotifier {
  final TransactionRepository _transactionRepository;
  final BudgetRepository _budgetRepository;
  final StorageService _storage;

  EditTransactionViewModel({
    required TransactionRepository transactionRepository,
    required BudgetRepository budgetRepository,
    required StorageService storage,
  }) : _transactionRepository = transactionRepository,
       _budgetRepository = budgetRepository,
       _storage = storage;

  // Factory constructor for easier initialization
  factory EditTransactionViewModel.create() {
    final storage = StorageService();
    final client = NetworkClient(storage);
    final transactionApi = TransactionApi(client);
    final budgetApi = BudgetApi(client);
    final transactionRepository = TransactionRepository(
      api: transactionApi,
      storage: storage,
    );
    final budgetRepository = BudgetRepository(api: budgetApi, storage: storage);

    return EditTransactionViewModel(
      transactionRepository: transactionRepository,
      budgetRepository: budgetRepository,
      storage: storage,
    );
  }

  // State variables
  bool _isLoading = false;
  bool _isLoadingData = true;
  String? _selectedType;
  String? _selectedCategory;
  BudgetModel? _selectedBudget;
  int _currentBudgetIndex = 0;
  DateTime _selectedDate = DateTime.now();

  List<CategoryModel> _categories = [];
  List<BudgetModel> _budgets = [];
  TransactionModel? _transaction;

  // Getters
  bool get isLoading => _isLoading;
  bool get isLoadingData => _isLoadingData;
  String? get selectedType => _selectedType;
  String? get selectedCategory => _selectedCategory;
  BudgetModel? get selectedBudget => _selectedBudget;
  int get currentBudgetIndex => _currentBudgetIndex;
  DateTime get selectedDate => _selectedDate;
  List<CategoryModel> get categories => _categories;
  List<BudgetModel> get budgets => _budgets;
  TransactionModel? get transaction => _transaction;

  // Filtered categories based on transaction type
  List<CategoryModel> get filteredCategories {
    if (_selectedType == null) return [];
    return _categories
        .where((cat) => cat.type.toLowerCase() == _selectedType!.toLowerCase())
        .toList();
  }

  // Initialize data
  Future<void> loadData(int transactionId) async {
    _isLoadingData = true;
    notifyListeners();

    try {
      // Load categories from storage
      final categories = await _storage.getCategories();

      // Load budgets from API
      final budgets = await _budgetRepository.getAllBudget();

      // Load transaction data
      final transaction = await _transactionRepository.getOneTransaction(
        transactionId,
      );

      _categories = categories;
      _budgets = budgets;
      _transaction = transaction;

      // Set initial values from transaction
      _selectedType = transaction.type;
      _selectedCategory = transaction.category;
      _selectedDate = transaction.transactionDate;

      // Find and set budget if exists
      if (transaction.budget != null && transaction.budget!.isNotEmpty) {
        final budgetIndex = _budgets.indexWhere(
          (b) => b.budgetName == transaction.budget,
        );
        if (budgetIndex != -1) {
          _currentBudgetIndex =
              budgetIndex + 1; // +1 because index 0 is "No Budget"
          _selectedBudget = _budgets[budgetIndex];
        }
      }

      _isLoadingData = false;
      notifyListeners();
    } catch (e) {
      _isLoadingData = false;
      notifyListeners();
      rethrow;
    }
  }

  // Update selected date
  void updateSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  // Update selected type
  void updateSelectedType(String? type) {
    _selectedType = type;
    _selectedCategory = null; // Reset category when type changes
    _selectedBudget = null; // Reset budget
    _currentBudgetIndex = 0;
    notifyListeners();
  }

  // Update selected category
  void updateSelectedCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // Update selected budget by index
  void updateBudgetByIndex(int index) {
    _currentBudgetIndex = index;
    if (index == 0) {
      _selectedBudget = null; // No Budget
    } else {
      _selectedBudget = _budgets[index - 1];
    }
    notifyListeners();
  }

  // Jump to budget page
  void resetBudgetToFirst() {
    _currentBudgetIndex = 0;
    _selectedBudget = null;
    notifyListeners();
  }

  // Submit edited transaction
  Future<void> submitEditTransaction({
    required int transactionId,
    required String name,
    required int amount,
    required String note,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _transactionRepository.editTransaction(
        transactionId,
        name,
        _selectedDate,
        amount,
        _selectedCategory ?? "",
        _selectedType ?? "Expenses",
        _selectedBudget?.budgetName,
        note,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Calculate budget percentage
  double getBudgetPercentage(BudgetModel budget) {
    return (budget.currentAmount / budget.amountLimit * 100).clamp(0, 100);
  }

  // Check if budget is over limit
  bool isBudgetOverLimit(BudgetModel budget) {
    return budget.currentAmount > budget.amountLimit;
  }
}
