import 'package:bill_tracker/model/bill_model.dart';
import 'package:bill_tracker/pages/Admin/blocs/admin_bloc.dart';
import 'package:bill_tracker/pages/Auth/blocs/auth_bloc.dart';
import 'package:bill_tracker/pages/Auth/views/auth.dart';
import 'package:bill_tracker/pages/Admin/views/inventory_entry_tab.dart'; // Ensure this matches your folder structure
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Provide the AdminBloc to the entire page
    return BlocProvider(
      create: (context) => AdminBloc()..add(FetchBillsEvent()),
      child: const AdminView(),
    );
  }
}

class AdminView extends StatefulWidget {
  const AdminView({super.key});

  @override
  State<AdminView> createState() => _AdminViewState();
}

class _AdminViewState extends State<AdminView> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF2D3E50);

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F7),
      appBar: AppBar(
        backgroundColor: primaryColor,
        title: const Text("Admin Dashboard", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        leading: BackButton(
          color: Colors.white,
          onPressed: () {
            context.read<AuthBloc>().add(SignOutEvent());
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const AuthPage()),
                  (route) => false,
            );
          },
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.blueAccent,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(icon: Icon(Icons.list_alt), text: "Transactions"),
            Tab(icon: Icon(Icons.add_box_outlined), text: "New Item"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          // Tab 1: Transaction History
          _TransactionHistoryTab(),
          // Tab 2: New Inventory Item (Separate File)
          InventoryEntryTab(),
        ],
      ),
    );
  }
}

class _TransactionHistoryTab extends StatefulWidget {
  const _TransactionHistoryTab();

  @override
  State<_TransactionHistoryTab> createState() => _TransactionHistoryTabState();
}

class _TransactionHistoryTabState extends State<_TransactionHistoryTab> {
  final TextEditingController _searchController = TextEditingController();
  DateTime? _selectedDate;
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BillModel> _applyFilters(List<BillModel> bills) {
    return bills.where((bill) {
      final matchesSearch = bill.inventoryItem.toLowerCase().contains(_searchQuery) ||
          bill.remark.toLowerCase().contains(_searchQuery);
      bool matchesDate = true;
      if (_selectedDate != null) {
        matchesDate = bill.date.year == _selectedDate!.year &&
            bill.date.month == _selectedDate!.month &&
            bill.date.day == _selectedDate!.day;
      }
      return matchesSearch && matchesDate;
    }).toList();
  }

  void _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2D3E50),
              onPrimary: Colors.white,
              onSurface: Color(0xFF2D3E50),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF2D3E50);

    return Column(
      children: [
        // --- SEARCH BAR ---
        Container(
          padding: const EdgeInsets.all(16),
          color: primaryColor,
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Search item...",
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                      prefixIcon: Icon(Icons.search, color: Colors.white.withOpacity(0.6)),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: _selectedDate != null ? Colors.blueAccent : Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.calendar_today, color: Colors.white),
                  onPressed: _pickDate,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  onPressed: () {
                    // Trigger the BLoC event to reload data
                    context.read<AdminBloc>().add(FetchBillsEvent());
                  },
                ),
              ),
              if (_searchQuery.isNotEmpty || _selectedDate != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => setState(() {
                      _searchController.clear();
                      _selectedDate = null;
                      FocusScope.of(context).unfocus();
                    }),
                  ),
                ),
            ],
          ),
        ),

        // --- LIST CONTENT ---
        Expanded(
          child: BlocBuilder<AdminBloc, AdminState>(
            builder: (context, state) {
              if (state is AdminLoading || state is InventoryOperationSuccess) {
                // Show loader if strictly loading OR if we just added an inventory item (and waiting for re-fetch)
                return const Center(child: CircularProgressIndicator(color: primaryColor));
              } else if (state is AdminError) {
                return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
              } else if (state is AdminEmpty) {
                return const Center(child: Text("No records found", style: TextStyle(color: Colors.grey, fontSize: 18)));
              } else if (state is AdminLoaded) {
                final filteredBills = _applyFilters(state.bills);
                if (filteredBills.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 48, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text("No matches found", style: TextStyle(color: Colors.grey[600])),
                      ],
                    ),
                  );
                }

                return Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 600),
                    margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                          ),
                          child: Row(
                            children: const [
                              Expanded(flex: 2, child: Text("DATE", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.grey))),
                              Expanded(flex: 3, child: Text("ITEM", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.grey))),
                              Expanded(flex: 2, child: Text("AMOUNT", textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.grey))),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: filteredBills.length,
                            itemBuilder: (context, index) {
                              return _AnimatedBillRow(
                                bill: filteredBills[index],
                                index: index,
                                key: ValueKey(filteredBills[index].id),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }
}


class _AnimatedBillRow extends StatelessWidget {
  final BillModel bill;
  final int index;

  const _AnimatedBillRow({super.key, required this.bill, required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showDetailSheet(context, bill),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(DateFormat('MMM dd').format(bill.date), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF2D3E50))),
                      Text(DateFormat('hh:mm a').format(bill.date), style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                    ],
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(bill.inventoryItem, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    "\$${bill.amount.toStringAsFixed(2)}",
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Colors.green),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDetailSheet(BuildContext context, BillModel bill) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            Text("Bill Details", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueGrey[800])),
            const SizedBox(height: 20),
            _detailRow(Icons.inventory, "Item", bill.inventoryItem),
            _detailRow(Icons.attach_money, "Amount", bill.amount.toString()),
            _detailRow(Icons.calendar_today, "Date", DateFormat('yyyy-MM-dd HH:mm').format(bill.date)),
            _detailRow(Icons.phone, "Contact", bill.contactNumber),
            _detailRow(Icons.note, "Remark", bill.remark),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blueGrey),
          const SizedBox(width: 12),
          Text("$label:", style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.grey)),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87))),
        ],
      ),
    );
  }
}