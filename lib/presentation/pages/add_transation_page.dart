import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cashi_finance_app/data/models/budget_model.dart';
import 'package:cashi_finance_app/presentation/view/add_transaction_viewmodel.dart';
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

  late PageController _budgetPageController;
  late AddTransactionViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _budgetPageController = PageController(viewportFraction: 0.85);
    _viewModel = AddTransactionViewModel.create();
    _viewModel.addListener(_onViewModelChanged);
    _loadData();
  }

  void _onViewModelChanged() {
    setState(() {});
  }

  Future<void> _loadData() async {
    try {
      await _viewModel.loadData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Gagal memuat data: $e")));
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    _budgetPageController.dispose();
    _viewModel.removeListener(_onViewModelChanged);
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      try {
        await _viewModel.submitTransaction(
          name: _nameController.text,
          amount: int.parse(_amountController.text),
          note: _noteController.text,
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
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Gagal membuat transaksi: $e")));
      }
    }
  }

  // Build "No Budget" card
  Widget _buildNoBudgetCard(int index) {
    final isSelected = _viewModel.currentBudgetIndex == index;
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      margin: EdgeInsets.symmetric(
        horizontal: 8,
        vertical: isSelected ? 0 : 12,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.grey[300]!, Colors.grey[400]!],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 2,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ]
            : [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            _budgetPageController.animateToPage(
              index,
              duration: Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          },
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.block, size: 48, color: Colors.grey[600]),
                SizedBox(height: 12),
                Text(
                  "Tanpa Budget",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Tidak menggunakan budget",
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Build budget card
  Widget _buildBudgetCard(BudgetModel budget, bool isSelected, int index) {
    final percentage = _viewModel.getBudgetPercentage(budget);
    final isOverBudget = _viewModel.isBudgetOverLimit(budget);

    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      margin: EdgeInsets.symmetric(
        horizontal: 8,
        vertical: isSelected ? 0 : 12,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isOverBudget
              ? [Color(0xFFEF5350), Color(0xFFE53935)]
              : [Color(0xFF26A69A), Color(0xFF00897B)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: Color(0xFF26A69A).withOpacity(0.4),
                  spreadRadius: 2,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ]
            : [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            _budgetPageController.animateToPage(
              index,
              duration: Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          },
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            budget.budgetName,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              budget.category,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      isOverBudget
                          ? Icons.warning_amber
                          : Icons.account_balance_wallet,
                      color: Colors.white,
                      size: 32,
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          NumberFormat.currency(
                            locale: 'id_ID',
                            symbol: 'Rp ',
                            decimalDigits: 0,
                          ).format(budget.currentAmount),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          "${percentage.toStringAsFixed(0)}%",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: percentage / 100,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        minHeight: 6,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "dari ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(budget.amountLimit)}",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('yyyy-MM-dd - HH:mm');

    if (_viewModel.isLoadingData) {
      return Scaffold(
        appBar: AppBar(
          title: Text("Tambah Transaksi"),
          leading: IconButton(
            onPressed: () => context.go("/transactions"),
            icon: Icon(Icons.arrow_back),
          ),
          backgroundColor: Color(0xFF80CBC4),
        ),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF80CBC4)),
        ),
      );
    }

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
                      initialDate: _viewModel.selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (pickedDate == null) return;

                    final pickedTime = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(
                        _viewModel.selectedDate,
                      ),
                    );

                    if (pickedTime == null) return;

                    final newDateTime = DateTime(
                      pickedDate.year,
                      pickedDate.month,
                      pickedDate.day,
                      pickedTime.hour,
                      pickedTime.minute,
                    );
                    _viewModel.updateSelectedDate(newDateTime);
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          dateFormat.format(_viewModel.selectedDate),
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
                    groupValue: _viewModel.selectedType,
                    onChanged: (val) {
                      _viewModel.updateSelectedType(val);
                      if (_viewModel.budgets.isNotEmpty &&
                          _budgetPageController.hasClients) {
                        _budgetPageController.jumpToPage(0);
                      }
                    },
                    title: Text("Income"),
                  ),
                  RadioListTile(
                    value: "Expenses",
                    groupValue: _viewModel.selectedType,
                    onChanged: (val) {
                      _viewModel.updateSelectedType(val);
                      if (_viewModel.budgets.isNotEmpty &&
                          _budgetPageController.hasClients) {
                        _budgetPageController.jumpToPage(0);
                      }
                    },
                    title: Text("Expenses"),
                  ),
                ],
              ),
              SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _viewModel.selectedCategory,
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
                items: _viewModel.filteredCategories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category.categoryName,
                        child: Text(category.categoryName),
                      ),
                    )
                    .toList(),
                onChanged: (val) => _viewModel.updateSelectedCategory(val),
                validator: (val) => val == null ? "Pilih kategori" : null,
                hint: _viewModel.filteredCategories.isEmpty
                    ? Text(
                        "Tidak ada kategori untuk ${_viewModel.selectedType ?? 'tipe ini'}",
                      )
                    : Text("Pilih Kategori"),
              ),

              SizedBox(height: 12),
              // Budget section - only for Expenses
              if (_viewModel.selectedType == 'Expenses') ...[
                Text(
                  "Budget (opsional)",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 8),
                if (_viewModel.budgets.isEmpty)
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Color(0xFF80CBC4)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "Tidak ada budget tersedia",
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                else
                  Column(
                    children: [
                      // Carousel Budget Cards
                      SizedBox(
                        height: 180,
                        child: PageView.builder(
                          controller: _budgetPageController,
                          onPageChanged: (index) {
                            _viewModel.updateBudgetByIndex(index);
                          },
                          itemCount:
                              _viewModel.budgets.length +
                              1, // +1 for "No Budget" option
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              // "No Budget" card
                              return _buildNoBudgetCard(index);
                            }

                            final budget = _viewModel.budgets[index - 1];
                            final isSelected =
                                _viewModel.currentBudgetIndex == index;
                            return _buildBudgetCard(budget, isSelected, index);
                          },
                        ),
                      ),
                      SizedBox(height: 12),
                      // Indicator dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _viewModel.budgets.length + 1,
                          (index) => Container(
                            margin: EdgeInsets.symmetric(horizontal: 4),
                            width: _viewModel.currentBudgetIndex == index
                                ? 24
                                : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _viewModel.currentBudgetIndex == index
                                  ? Color(0xFF26A69A)
                                  : Color(0xFF80CBC4).withOpacity(0.3),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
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
                onPressed: _viewModel.isLoading ? null : _submit,
                child: _viewModel.isLoading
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
