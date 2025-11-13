import 'package:flutter/material.dart';
import 'package:cashi_finance_app/data/models/category_model.dart';

class CategoryDropdown extends StatelessWidget {
  final String? selectedCategory;
  final List<CategoryModel> filteredCategories;
  final Function(String?) onChanged;
  final String? Function(String?)? validator;
  final String? selectedType;

  const CategoryDropdown({
    super.key,
    required this.selectedCategory,
    required this.filteredCategories,
    required this.onChanged,
    this.validator,
    this.selectedType,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: selectedCategory,
      decoration: InputDecoration(
        labelText: "Kategori",
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF80CBC4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF26A69A), width: 2),
        ),
      ),
      items: filteredCategories
          .map(
            (category) => DropdownMenuItem(
              value: category.categoryName,
              child: Text(category.categoryName),
            ),
          )
          .toList(),
      onChanged: onChanged,
      validator: validator,
      hint: filteredCategories.isEmpty
          ? Text("Tidak ada kategori untuk ${selectedType ?? 'tipe ini'}")
          : const Text("Pilih Kategori"),
    );
  }
}
