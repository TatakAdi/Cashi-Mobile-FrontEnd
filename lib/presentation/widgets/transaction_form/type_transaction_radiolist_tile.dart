import 'package:flutter/material.dart';

class TypeTransactionRadiolistTile extends StatelessWidget {
  final String? selectedType;
  final Function(String?) onChanged;
  final PageController? budgetPageController;
  final bool hasBudgets;

  const TypeTransactionRadiolistTile({
    super.key,
    required this.selectedType,
    required this.onChanged,
    this.budgetPageController,
    this.hasBudgets = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Tipe Transaksi",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        RadioListTile(
          value: "Income",
          groupValue: selectedType,
          onChanged: (val) {
            onChanged(val);
            if (hasBudgets &&
                budgetPageController != null &&
                budgetPageController!.hasClients) {
              budgetPageController!.jumpToPage(0);
            }
          },
          title: Text("Income"),
        ),
        RadioListTile(
          value: "Expenses",
          groupValue: selectedType,
          onChanged: (val) {
            onChanged(val);
            if (hasBudgets &&
                budgetPageController != null &&
                budgetPageController!.hasClients) {
              budgetPageController!.jumpToPage(0);
            }
          },
          title: Text("Expenses"),
        ),
      ],
    );
  }
}
