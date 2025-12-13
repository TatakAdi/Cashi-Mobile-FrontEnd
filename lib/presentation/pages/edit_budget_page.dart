import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/services/storage.service.dart';
import '../../core/services/network_client.dart';
import '../../data/models/category_model.dart';
import '../../data/api/budget.dart';
import '../../data/repository/budget_repository.dart';
import '../view/edit_budget_viewmodel.dart';

class EditBudgetPage extends StatelessWidget {
  final int budgetId;

  const EditBudgetPage({super.key, required this.budgetId});

  @override
  Widget build(BuildContext context) {
    final storage = StorageService();
    final client = NetworkClient(storage);
    final budgetApi = BudgetApi(client);
    final budgetRepository = BudgetRepository(api: budgetApi, storage: storage);

    return ChangeNotifierProvider(
      create: (_) =>
          EditBudgetViewModel(budgetRepository)..fetchBudgetDetail(budgetId),
      child: _EditBudgetView(budgetId: budgetId),
    );
  }
}

class _EditBudgetView extends StatefulWidget {
  final int budgetId;

  const _EditBudgetView({required this.budgetId});

  @override
  State<_EditBudgetView> createState() => _EditBudgetViewState();
}

class _EditBudgetViewState extends State<_EditBudgetView> {
  final _formKey = GlobalKey<FormState>();
  final _budgetNameController = TextEditingController();
  final _amountController = TextEditingController();
  final _storage = StorageService();

  String? _selectedCategory;
  String? _selectedMonth;
  int? _selectedYear;

  // Categories akan diambil dari storage
  List<CategoryModel> _userCategories = [];
  bool _loadingCategories = true;

  // Daftar bulan
  final List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  // Generate list of years (current year - 5 to current year + 5)
  List<int> _generateYears() {
    final currentYear = DateTime.now().year;
    return List.generate(11, (index) => currentYear - 5 + index);
  }

  @override
  void initState() {
    super.initState();
    _loadCategoriesFromStorage();
  }

  Future<void> _loadCategoriesFromStorage() async {
    setState(() {
      _loadingCategories = true;
    });

    try {
      final categories = await _storage.getCategories();

      // Filter hanya kategori dengan tipe Expenses
      final expenseCategories = categories
          .where((cat) => cat.type.toLowerCase() == 'expenses')
          .toList();

      setState(() {
        _userCategories = expenseCategories;
        _loadingCategories = false;
      });

      if (expenseCategories.isEmpty) {
        // Show info if no expense categories found
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.white),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Tidak ada kategori pengeluaran. Silakan buat kategori pengeluaran terlebih dahulu.',
                    ),
                  ),
                ],
              ),
              backgroundColor: Colors.orange,
              behavior: SnackBarBehavior.floating,
              action: SnackBarAction(
                label: 'Buat',
                textColor: Colors.white,
                onPressed: () {
                  context.go('/addCategory');
                },
              ),
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _loadingCategories = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat kategori: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Populate form dengan data budget yang ada
  void _populateForm(EditBudgetViewModel vm) {
    if (vm.budget != null && _budgetNameController.text.isEmpty) {
      _budgetNameController.text = vm.budget!.budgetName;

      // Format amount dengan pemisah ribuan
      final formatter = NumberFormat('#,###', 'id_ID');
      _amountController.text = formatter.format(vm.budget!.amountLimit.toInt());

      _selectedCategory = vm.budget!.category;
      _selectedMonth = vm.budget!.month;
      _selectedYear = vm.budget!.year;
    }
  }

  @override
  void dispose() {
    _budgetNameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      final vm = context.read<EditBudgetViewModel>();

      // Parse amount (hapus formatting)
      final amountString = _amountController.text
          .replaceAll('.', '')
          .replaceAll(',', '');
      final amount = int.tryParse(amountString) ?? 0;

      if (amount <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.white),
                SizedBox(width: 12),
                Text('Jumlah budget tidak valid'),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      // Call viewmodel to update budget
      final success = await vm.updateBudget(
        id: widget.budgetId,
        budgetName: _budgetNameController.text,
        amount: amount,
        category: _selectedCategory!,
        month: _selectedMonth!,
        year: _selectedYear!,
      );

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle_outline, color: Colors.white),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      vm.successMessage ?? 'Budget berhasil diupdate!',
                    ),
                  ),
                ],
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
          // Navigate back to budget detail
          context.go('/budgets/${widget.budgetId}');
        } else {
          if (vm.sessionExpired) {
            context.go('/login');
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.white),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(vm.errorMessage ?? 'Gagal mengupdate budget'),
                    ),
                  ],
                ),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EditBudgetViewModel>();

    // Populate form saat budget data sudah di-load
    if (!vm.loadingBudget && vm.budget != null) {
      _populateForm(vm);
    }

    // Loading state saat fetch budget detail
    if (vm.loadingBudget) {
      return Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: Text('Edit Budget'),
          backgroundColor: Color(0xFF80CBC4),
          elevation: 0,
        ),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF80CBC4)),
        ),
      );
    }

    // Error state
    if (vm.errorMessage != null && vm.budget == null) {
      return Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: Text('Edit Budget'),
          backgroundColor: Color(0xFF80CBC4),
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red),
              SizedBox(height: 16),
              Text(
                'Gagal memuat data budget',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  vm.errorMessage ?? 'Terjadi kesalahan',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
              SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => context.pop(),
                icon: Icon(Icons.arrow_back),
                label: Text('Kembali'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF80CBC4),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Edit Budget'),
        backgroundColor: Color(0xFF80CBC4),
        elevation: 0,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                // Header Section with Icon
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF80CBC4), Color(0xFF4DB6AC)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.edit, size: 40, color: Colors.white),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Edit Budget Anda',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Perbarui rencana keuangan Anda',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                ),

                // Form Section
                Padding(
                  padding: EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Budget Name Field
                        _buildSectionLabel('Nama Budget'),
                        SizedBox(height: 8),
                        TextFormField(
                          controller: _budgetNameController,
                          decoration: InputDecoration(
                            hintText: 'Contoh: Budget Belanja Bulanan',
                            prefixIcon: Icon(
                              Icons.label_outline,
                              color: Color(0xFF80CBC4),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Color(0xFF80CBC4),
                                width: 2,
                              ),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Nama budget harus diisi';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 20),

                        // Amount Field
                        _buildSectionLabel('Jumlah Budget'),
                        SizedBox(height: 8),
                        TextFormField(
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            _ThousandsSeparatorInputFormatter(),
                          ],
                          decoration: InputDecoration(
                            hintText: '0',
                            prefixIcon: Padding(
                              padding: EdgeInsets.all(16),
                              child: Text(
                                'Rp',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Color(0xFF80CBC4),
                                width: 2,
                              ),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Jumlah budget harus diisi';
                            }
                            final numValue = int.tryParse(
                              value.replaceAll('.', '').replaceAll(',', ''),
                            );
                            if (numValue == null || numValue <= 0) {
                              return 'Jumlah budget tidak valid';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 20),

                        // Category Dropdown
                        _buildSectionLabel('Kategori'),
                        SizedBox(height: 8),
                        _loadingCategories
                            ? Container(
                                padding: EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey[300]!),
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFF80CBC4),
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Text('Memuat kategori...'),
                                  ],
                                ),
                              )
                            : DropdownButtonFormField<String>(
                                value: _selectedCategory,
                                decoration: InputDecoration(
                                  prefixIcon: Icon(
                                    Icons.category_outlined,
                                    color: Color(0xFF80CBC4),
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: Colors.grey[300]!,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: Color(0xFF80CBC4),
                                      width: 2,
                                    ),
                                  ),
                                ),
                                hint: Text('Pilih kategori'),
                                items: _userCategories.map((category) {
                                  return DropdownMenuItem<String>(
                                    value: category.categoryName,
                                    child: Row(
                                      children: [
                                        // Icon pengeluaran
                                        Icon(
                                          Icons.trending_down,
                                          color: Colors.red,
                                          size: 18,
                                        ),
                                        SizedBox(width: 8),
                                        Text(category.categoryName),
                                      ],
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedCategory = value;
                                  });
                                },
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Kategori harus dipilih';
                                  }
                                  return null;
                                },
                              ),
                        SizedBox(height: 20),

                        // Month Dropdown
                        _buildSectionLabel('Bulan'),
                        SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _selectedMonth,
                          decoration: InputDecoration(
                            prefixIcon: Icon(
                              Icons.calendar_month,
                              color: Color(0xFF80CBC4),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Color(0xFF80CBC4),
                                width: 2,
                              ),
                            ),
                          ),
                          hint: Text('Pilih bulan'),
                          items: _months.map((month) {
                            return DropdownMenuItem<String>(
                              value: month,
                              child: Text(month),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedMonth = value;
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Bulan harus dipilih';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 20),

                        // Year Dropdown
                        _buildSectionLabel('Tahun'),
                        SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          value: _selectedYear,
                          decoration: InputDecoration(
                            prefixIcon: Icon(
                              Icons.calendar_today,
                              color: Color(0xFF80CBC4),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Color(0xFF80CBC4),
                                width: 2,
                              ),
                            ),
                          ),
                          hint: Text('Pilih tahun'),
                          items: _generateYears().map((year) {
                            return DropdownMenuItem<int>(
                              value: year,
                              child: Text(year.toString()),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedYear = value;
                            });
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Tahun harus dipilih';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 32),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: vm.loading ? null : _handleSubmit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF80CBC4),
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: Colors.grey[300],
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: vm.loading
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Text('Menyimpan...'),
                                    ],
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.save_outlined),
                                      SizedBox(width: 8),
                                      Text(
                                        'Simpan Perubahan',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Colors.grey[800],
      ),
    );
  }
}

// Custom formatter untuk pemisah ribuan
class _ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Hapus semua karakter non-digit
    String digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');

    if (digitsOnly.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Format dengan pemisah ribuan
    final formatter = NumberFormat('#,###', 'id_ID');
    final formattedValue = formatter.format(int.parse(digitsOnly));

    return TextEditingValue(
      text: formattedValue,
      selection: TextSelection.collapsed(offset: formattedValue.length),
    );
  }
}
