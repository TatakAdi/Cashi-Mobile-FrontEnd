class BudgetModel {
  final int id;
  final String budgetName;
  final String category;
  final String month;
  final int year;
  final double currentAmount;
  final double amountLimit;

  BudgetModel({
    required this.id,
    required this.budgetName,
    required this.category,
    required this.month,
    required this.year,
    required this.amountLimit,
    required this.currentAmount,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: json['id'],
      budgetName: json['budgetName'],
      category: json['category'],
      month: json['Month'],
      year: json['Year'],
      amountLimit: json['amount_limit'] is double
          ? json['amount_limit']
          : double.parse(json['amount_limit'].toString()),
      currentAmount: json['current_amount'] is double
          ? json['current_amount']
          : double.parse(json['current_amount'].toString()),
    );
  }
}
