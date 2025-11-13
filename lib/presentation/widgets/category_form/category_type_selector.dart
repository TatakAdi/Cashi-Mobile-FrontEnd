import 'package:flutter/material.dart';

class CategoryTypeSelector extends StatelessWidget {
  final String? selectedType;
  final Function(String?) onChanged;

  const CategoryTypeSelector({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Tipe Kategori",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF212121),
          ),
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildTypeOption(
                context,
                type: "Income",
                label: "Pemasukan",
                icon: Icons.trending_up,
                color: Color(0xFF4CAF50),
                isSelected: selectedType == "Income",
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildTypeOption(
                context,
                type: "Expenses",
                label: "Pengeluaran",
                icon: Icons.trending_down,
                color: Color(0xFFEF5350),
                isSelected: selectedType == "Expenses",
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTypeOption(
    BuildContext context, {
    required String type,
    required String label,
    required IconData icon,
    required Color color,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () => onChanged(type),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.white,
          border: Border.all(
            color: isSelected ? color : Color(0xFFE0E0E0),
            width: isSelected ? 2 : 1.5,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? color.withOpacity(0.2)
                    : color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? color : Color(0xFF757575),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
