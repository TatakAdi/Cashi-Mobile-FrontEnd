import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/budget_model.dart';
import '../view/edit_transaction_viewmodel.dart';
import '../widgets/transaction_form/budget_card_carousel_item.dart';
import '../widgets/transaction_form/nobudget_card_carousel_item.dart';
import '../widgets/transaction_form/category_dropdown.dart';
import '../widgets/transaction_form/type_transaction_radiolist_tile.dart';
import '../widgets/transaction_form/date_input_textfield.dart';
import '../widgets/transaction_form/amount_input_textfield.dart';
import '../widgets/transaction_form/transaction_name_input_textfield.dart';
import 'package:go_router/go_router.dart';

class EditTransactionPage extends StatefulWidget {
  final int transactionId;

  const EditTransactionPage({super.key, required this.transactionId});

  @override
  State<EditTransactionPage> createState() => _EditTransactionPageState();
}

class _EditTransactionPageState extends State<EditTransactionPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late PageController _budgetPageController;
  late EditTransactionViewModel _viewModel;
  bool _isPageControllerInitialized = false;

  @override
  void initState() {
    super.initState();
    // Initialize with default page 0, will be updated after data loads
    _budgetPageController = PageController(
      viewportFraction: 0.85,
      initialPage: 0,
    );
    _viewModel = EditTransactionViewModel.create();
    _viewModel.addListener(_onViewModelChanged);
    _loadData();
  }

  void _onViewModelChanged() {
    setState(() {});
  }

  Future<void> _loadData() async {
    try {
      await _viewModel.loadData(widget.transactionId);

      // Populate form fields with existing transaction data
      if (_viewModel.transaction != null) {
        _nameController.text = _viewModel.transaction!.title;
        _amountController.text = _viewModel.transaction!.amount.toString();
        _noteController.text = _viewModel.transaction!.note ?? '';

        // Recreate PageController with correct initial page
        if (_viewModel.currentBudgetIndex > 0 &&
            !_isPageControllerInitialized) {
          _budgetPageController.dispose();
          _budgetPageController = PageController(
            viewportFraction: 0.85,
            initialPage: _viewModel.currentBudgetIndex,
          );
          _isPageControllerInitialized = true;
        }
      }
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
        await _viewModel.submitEditTransaction(
          transactionId: widget.transactionId,
          name: _nameController.text,
          amount: int.parse(_amountController.text),
          note: _noteController.text,
        );

        if (mounted) {
          await showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: Text("Sukses"),
              content: Text("Transaksi berhasil diupdate"),
              actions: [
                TextButton(
                  onPressed: () {
                    context.pop();
                    context.go("/transactions");
                  },
                  child: Text("OK"),
                ),
              ],
            ),
          );
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal mengupdate transaksi: $e")),
        );
      }
    }
  }

  // Build "No Budget" card
  Widget _buildNoBudgetCard(int index) {
    final isSelected = _viewModel.currentBudgetIndex == index;
    return NobudgetCardCarouselItem(
      index: index,
      isSelected: isSelected,
      animateToPage:
          (int pageIndex, {required Duration duration, required Curve curve}) {
            _budgetPageController.animateToPage(
              pageIndex,
              duration: duration,
              curve: curve,
            );
          },
    );
  }

  // Build budget card
  Widget _buildBudgetCard(BudgetModel budget, bool isSelected, int index) {
    final percentage = _viewModel.getBudgetPercentage(budget);
    final isOverBudget = _viewModel.isBudgetOverLimit(budget);

    return BudgetCardCarouselItem(
      isSelected: isSelected,
      index: index,
      percentage: percentage,
      isOverBudget: isOverBudget,
      budgetName: budget.budgetName,
      category: budget.category,
      currentAmount: budget.currentAmount.toDouble(),
      amountLimit: budget.amountLimit.toDouble(),
      animateToPage:
          (int pageIndex, {required Duration duration, required Curve curve}) {
            _budgetPageController.animateToPage(
              pageIndex,
              duration: duration,
              curve: curve,
            );
          },
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('yyyy-MM-dd - HH:mm');

    if (_viewModel.isLoadingData) {
      return Scaffold(
        appBar: AppBar(
          title: Text("Edit Transaksi"),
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
        title: Text("Edit Transaksi"),
        leading: IconButton(
          onPressed: () => context.pop(),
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
              TransactionNameInputTextfield(controller: _nameController),
              SizedBox(height: 5),
              AmountInputTextfield(controller: _amountController),
              SizedBox(height: 12),
              DateInputTextfield(
                selectedDate: _viewModel.selectedDate,
                onDateChanged: (newDate) =>
                    _viewModel.updateSelectedDate(newDate),
                dateFormat: dateFormat,
              ),

              SizedBox(height: 12),
              TypeTransactionRadiolistTile(
                selectedType: _viewModel.selectedType,
                onChanged: (val) => _viewModel.updateSelectedType(val),
                budgetPageController: _budgetPageController,
                hasBudgets: _viewModel.budgets.isNotEmpty,
              ),
              SizedBox(height: 12),
              CategoryDropdown(
                selectedCategory: _viewModel.selectedCategory,
                filteredCategories: _viewModel.filteredCategories,
                onChanged: (val) => _viewModel.updateSelectedCategory(val),
                validator: (val) => val == null ? "Pilih kategori" : null,
                selectedType: _viewModel.selectedType,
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
                    : Text("Update Transaksi"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
