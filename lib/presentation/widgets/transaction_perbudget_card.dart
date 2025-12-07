import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

class TransactionPerbudgetCard extends StatelessWidget {
  final int id;
  final String title;
  final double amount;
  final DateTime date;

  const TransactionPerbudgetCard({
    super.key,
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        context.push('/transactions/$id');
      },
      child: Card(
        elevation: 1,
        margin: EdgeInsets.only(bottom: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Color(0xFF80CBC4).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.shopping_bag_outlined, color: Color(0xFF4DB6AC)),
          ),
          title: Text(
            title,
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          subtitle: Text(
            DateFormat('dd MMM yyyy, HH:mm').format(date),
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
          trailing: Text(
            "Rp ${NumberFormat('#,###', 'id_ID').format(amount)}",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Colors.red,
            ),
          ),
        ),
      ),
    );
  }
}
