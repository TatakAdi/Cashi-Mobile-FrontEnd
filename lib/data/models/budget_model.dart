class BudgetModel {
  final int id;
  final String budgetName;
  final String category;
  final String month;
  final int year;
  final double currentAmount;
  final double amountLimit;
  final List<BudgetTransaction> transactions;

  BudgetModel({
    required this.id,
    required this.budgetName,
    required this.category,
    required this.month,
    required this.year,
    required this.amountLimit,
    required this.currentAmount,
    required this.transactions,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: json['id'] is int
          ? json['id']
          : (json['id'] != null ? int.parse(json['id'].toString()) : 0),
      budgetName: json['budgetName'] ?? '',
      category: json['category'] ?? '',
      month: json['Month'] ?? '',
      year: json['Year'] is int
          ? json['Year']
          : (json['Year'] != null
                ? int.parse(json['Year'].toString())
                : DateTime.now().year),
      amountLimit: _parseDouble(json['amount_limit']),
      currentAmount: _parseDouble(json['current_amount']),
      transactions:
          (json['transactions'] as List<dynamic>?)
              ?.map((t) => BudgetTransaction.fromJson(t))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'budgetName': budgetName,
      'category': category,
      'Month': month,
      'Year': year,
      'amount_limit': amountLimit,
      'current_amount': currentAmount,
      'transactions': transactions.map((t) => t.toJson()).toList(),
    };
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    try {
      return double.parse(value.toString());
    } catch (e) {
      return 0.0;
    }
  }
}

class BudgetTransaction {
  final int id;
  final String transactionName;
  final double amount;
  final DateTime transactionDate;

  BudgetTransaction({
    required this.id,
    required this.transactionName,
    required this.amount,
    required this.transactionDate,
  });

  factory BudgetTransaction.fromJson(Map<String, dynamic> json) {
    return BudgetTransaction(
      id: json['id'] is int
          ? json['id']
          : (json['id'] != null ? int.parse(json['id'].toString()) : 0),
      transactionName: json['transactionName'] ?? '',
      amount: _parseDouble(json['amount']),
      transactionDate: json['transactionDate'] != null
          ? DateTime.parse(json['transactionDate'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transactionName': transactionName,
      'amount': amount,
      'transactionDate': transactionDate.toIso8601String(),
    };
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    try {
      return double.parse(value.toString());
    } catch (e) {
      return 0.0;
    }
  }
}
