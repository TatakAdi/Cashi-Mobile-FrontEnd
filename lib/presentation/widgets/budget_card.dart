import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

class BudgetCard extends StatelessWidget {
  final int id;
  final String budgetName;
  final double amountLimit;
  final double curentAmount;
  final String category;
  final String month;
  final int year;
  const BudgetCard({
    super.key,
    required this.id,
    required this.budgetName,
    required this.amountLimit,
    required this.curentAmount,
    required this.category,
    required this.month,
    required this.year,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 2,
    );

    final progress = (curentAmount / amountLimit).clamp(0.0, 1.0);

    Color progressColor;
    if (progress >= 0.5) {
      progressColor = Colors.green;
    } else if (progress >= 0.25) {
      progressColor = Colors.yellow[700]!;
    } else if (progress >= 0.10) {
      progressColor = Colors.orange;
    } else {
      progressColor = Colors.red;
    }
    return InkWell(
      onTap: () {
        context.push("/budgets/$id");
      },
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Color(0xFFFBF8EF),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              budgetName,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              'Periode Budget : $month $year',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w300,
                color: Colors.grey,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Sisa uang tersedia'),
                Text(currencyFormatter.format(curentAmount)),
              ],
            ),
            Stack(
              alignment: Alignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor: Colors.grey,
                    color: progressColor,
                  ),
                ),
                Text(
                  '${(progress * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('0'),
                Text(currencyFormatter.format(amountLimit)),
              ],
            ),

            SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                category,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
