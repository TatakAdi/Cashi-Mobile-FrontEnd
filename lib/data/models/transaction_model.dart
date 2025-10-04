class TransactionModel {
  final int id;
  final String title;
  final DateTime transactionDate;
  final String type;
  final String category;
  final int amount;
  String? budget;
  String? note;

  TransactionModel({
    required this.id,
    required this.title,
    required this.transactionDate,
    required this.type,
    required this.category,
    required this.amount,
    this.budget,
    this.note,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      title: json['transactionName'],
      transactionDate: DateTime.parse(json['transactionDate']),
      type: json['type'],
      category: json['category'],
      amount: json['amount'] is int
          ? json['amount']
          : int.parse(json['amount'].toString()),
      budget: json['budget'],
      note: json['note'],
    );
  }
}
