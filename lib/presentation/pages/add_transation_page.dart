import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cashi_finance_app/data/repository/transaction_repository.dart';
import 'package:cashi_finance_app/core/services/network_client.dart';
import 'package:cashi_finance_app/core/services/storage.service.dart';
import 'package:cashi_finance_app/data/api/transaction.dart';
import 'package:go_router/go_router.dart';

class AddTransactionPage extends StatefulWidget {
  const AddTransactionPage({super.key});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  String? _selectedType;
  String? _selectedCategory;
  String? _selectedBudget;

  late TransactionRepository _repository;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final storage = StorageService();
    final client = NetworkClient(storage);
    final api = TransactionApi(client);
    _repository = TransactionRepository(api: api, storage: storage);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        await _repository.createTrasaction(
          _nameController.text,
          _selectedDate,
          int.parse(_amountController.text),
          _selectedCategory ?? "",
          _selectedType ?? "Expenses",
          _selectedBudget,
          _noteController.text,
        );

        if (mounted) {
          await showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: Text("Sukses"),
              content: Text("Transaksi berhasil dibuat"),
              actions: [
                TextButton(
                  onPressed: () {
                    context.pop();
                    context.go("/home");
                  },
                  child: Text("OK"),
                ),
              ],
            ),
          );
        }
        // balik ke halaman sebelumnya
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Gagal membuat transaksi: $e")));
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('yyyy-MM-dd - HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text("Tambah Transaksi"),
        leading: IconButton(
          onPressed: () => context.go("/transactions"),
          icon: Icon(Icons.arrow_back),
        ),
        backgroundColor: Color(0xFF80CBC4),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: "Nama Transaksi",
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF80CBC4)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF80CBC4)),
                  ),
                ),
                validator: (val) =>
                    val == null || val.isEmpty ? "Nama wajib diisi" : null,
              ),
              SizedBox(height: 5),
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(
                  labelText: "Jumlah",
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF80CBC4)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF80CBC4)),
                  ),
                ),
                keyboardType: TextInputType.number,
                validator: (val) =>
                    val == null || val.isEmpty ? "Jumlah wajib diisi" : null,
              ),
              SizedBox(height: 12),
              InputDecorator(
                decoration: InputDecoration(
                  labelText: "Tanggal & Waktu",
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color(0xFF80CBC4)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color(0xFF26A69A), width: 2),
                  ),
                ),
                child: InkWell(
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (pickedDate == null) return;

                    final pickedTime = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(_selectedDate),
                    );

                    if (pickedTime == null) return;

                    final newDateTime = DateTime(
                      pickedDate.year,
                      pickedDate.month,
                      pickedDate.day,
                      pickedTime.hour,
                      pickedTime.minute,
                    );
                    setState(() => _selectedDate = newDateTime);
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          dateFormat.format(_selectedDate),
                          style: TextStyle(fontSize: 16),
                        ),
                        Icon(Icons.calendar_today, color: Color(0xFF80CBC4)),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Tipe Transaksi",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  RadioListTile(
                    value: "Income",
                    groupValue: _selectedType,
                    onChanged: (val) => setState(() => _selectedType = val),
                    title: Text("Income"),
                  ),
                  RadioListTile(
                    value: "Expenses",
                    groupValue: _selectedType,
                    onChanged: (val) => setState(() => _selectedType = val),
                    title: Text("Expenses"),
                  ),
                ],
              ),
              SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  labelText: "Kategori",
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF80CBC4)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF26A69A),
                      width: 2,
                    ),
                  ),
                ),
                items: [
                  DropdownMenuItem(value: "Makanan", child: Text("Makanan")),
                  DropdownMenuItem(
                    value: "Utilities",
                    child: Text("Utilities"),
                  ),
                  DropdownMenuItem(value: "Gaji", child: Text("Gaji")),
                ],
                onChanged: (val) => setState(() => _selectedCategory = val),
                validator: (val) => val == null ? "Pilih kategori" : null,
              ),

              SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedBudget,
                decoration: InputDecoration(
                  labelText: "Budget (opsional)",
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF80CBC4)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF26A69A),
                      width: 2,
                    ),
                  ),
                ),
                items: [
                  DropdownMenuItem(value: "Makanan", child: Text("Makanan")),
                  DropdownMenuItem(value: "Bensin", child: Text("Bensin")),
                ],
                onChanged: _selectedType == 'Income'
                    ? null
                    : (val) => setState(() => _selectedBudget = val),
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: "Catatan (opsional)",
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color(0xFF80CBC4)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color(0xFF26A69A), width: 2),
                  ),
                ),
                maxLines: 3,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text("Buat Transaksi"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
