import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AmountInputTextfield extends StatelessWidget {
  final TextEditingController controller;
  const AmountInputTextfield({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Color(0xFF26A69A),
      ),
      decoration: InputDecoration(
        labelText: "Jumlah",
        labelStyle: TextStyle(color: Color(0xFF757575)),
        hintText: "Masukkan nominal",
        hintStyle: TextStyle(color: Color(0xFFBDBDBD), fontSize: 14),
        prefixIcon: Container(
          margin: EdgeInsets.all(12),
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Color(0xFF80CBC4).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.payments_outlined,
            color: Color(0xFF26A69A),
            size: 20,
          ),
        ),
        prefixText: "Rp ",
        prefixStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Color(0xFF26A69A),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Color(0xFFE0E0E0), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Color(0xFF26A69A), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Color(0xFFEF5350), width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Color(0xFFEF5350), width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (val) =>
          val == null || val.isEmpty ? "Jumlah wajib diisi" : null,
    );
  }
}
