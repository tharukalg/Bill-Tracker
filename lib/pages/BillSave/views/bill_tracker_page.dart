import 'package:bill_tracker/pages/Auth/blocs/auth_bloc.dart';
import 'package:bill_tracker/pages/Auth/views/auth.dart';
import 'package:bill_tracker/pages/BillSave/blocs/billSave/bill_saving_bloc.dart';
import 'package:bill_tracker/pages/BillSave/blocs/sms/sms_send_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'inventory_search.dart';
import 'transaction_inputs.dart';

class BillTrackerPage extends StatelessWidget {
  const BillTrackerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => SmsSendBloc()),
        BlocProvider(create: (context) => BillSavingBloc()),
        BlocProvider(create: (context) => AuthBloc()),
      ],
      child: const BillTrackerView(),
    );
  }
}

class BillTrackerView extends StatefulWidget {
  const BillTrackerView({super.key});

  @override
  State<BillTrackerView> createState() => _BillTrackerViewState();
}

class _BillTrackerViewState extends State<BillTrackerView> with SingleTickerProviderStateMixin {
  String? _selectedInventoryItem;
  DateTime? _selectedDate;
  final TextEditingController _priceCtrl = TextEditingController();
  final TextEditingController _contactCtrl = TextEditingController();
  final TextEditingController _remarkCtrl = TextEditingController();

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _priceCtrl.dispose();
    _contactCtrl.dispose();
    _remarkCtrl.dispose();
    super.dispose();
  }

  void _submitForm(BuildContext context) {
    if (_selectedInventoryItem == null || _selectedDate == null || _priceCtrl.text.isEmpty || _contactCtrl.text.isEmpty) {
      _showError("Please fill in all required fields.");
      return;
    }

    // Dismiss keyboard before submitting
    FocusScope.of(context).unfocus();

    // Step 1: Save to Database
    context.read<BillSavingBloc>().add(
        SaveBillToDb(
          inventoryItem: _selectedInventoryItem!,
          amount: double.tryParse(_priceCtrl.text) ?? 0.0,
          date: _selectedDate!,
          contactNumber: _contactCtrl.text,
          remark: _remarkCtrl.text,
        )
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF2D3E50);

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F7),
      appBar: AppBar(
        toolbarHeight: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: primaryColor,
          statusBarIconBrightness: Brightness.light,
        ),
      ),
      // LISTEN TO BLOCS
      body: MultiBlocListener(
        listeners: [
          BlocListener<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state is AuthUnauthenticated) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const AuthPage()),
                      (route) => false,
                );
              } else if (state is AuthError) {
                _showError("Logout failed: ${state.message}");
              }
            },
          ),
          BlocListener<BillSavingBloc, BillSavingState>(
            listener: (context, state) {
              if (state is BillSavingLoading) {
                // Optional: Show loading indicator specifically for DB
              }
              else if (state is BillSavingSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Saved to Database. Sending SMS..."), backgroundColor: Colors.blueGrey, duration: Duration(seconds: 1)),
                );

                context.read<SmsSendBloc>().add(
                    SendBillDetailsSms(
                      phoneNumber: _contactCtrl.text,
                      inventoryItem: _selectedInventoryItem!,
                      price: _priceCtrl.text,
                      date: _selectedDate!,
                      remark: _remarkCtrl.text,
                    )
                );
              }
              else if (state is BillSavingFailure) {
                _showError(state.error);
              }
            },
          ),
          BlocListener<SmsSendBloc, SmsSendState>(
            listener: (context, state) {
              if (state is SmsSendSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(children: [const Icon(Icons.check_circle, color: Colors.white), const SizedBox(width: 8), Text(state.message)]),
                    backgroundColor: Colors.green,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                // Clear form on total success
                _priceCtrl.clear();
                _contactCtrl.clear();
                _remarkCtrl.clear();
              } else if (state is SmsSendFailure) {
                _showError("Database saved, but SMS failed: ${state.error}");
              }
            },
          ),
        ],
        // *** ADDED: GestureDetector to handle outside clicks ***
        child: GestureDetector(
          onTap: () {
            // This dismisses the keyboard when tapping anywhere outside a text field
            FocusScope.of(context).unfocus();
          },
          child: SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(primaryColor, context),
                const SizedBox(height: 100,),
                Transform.translate(
                  offset: const Offset(0, -60),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        Container(
                          constraints: const BoxConstraints(maxWidth: 500),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))],
                          ),
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            children: [
                              _sectionTitle("Transaction Details", Icons.receipt_long),
                              const SizedBox(height: 20),
                              _slideInWidget(0, InventorySearch(onItemSelected: (item) => setState(() => _selectedInventoryItem = item))),
                              const SizedBox(height: 20),
                              _slideInWidget(1, Row(children: [
                                Expanded(child: DateSelector(onDateSelected: (d) => setState(() => _selectedDate = d))),
                                const SizedBox(width: 16),
                                Expanded(child: PriceInput(controller: _priceCtrl)),
                              ])),
                              const SizedBox(height: 32),
                              const Divider(height: 1, color: Colors.black12),
                              const SizedBox(height: 32),
                              _sectionTitle("Vendor & SMS", Icons.sms_outlined),
                              const SizedBox(height: 20),
                              _slideInWidget(2, ContactInput(controller: _contactCtrl)),
                              const SizedBox(height: 20),
                              _slideInWidget(3, RemarkInput(controller: _remarkCtrl)),
                              const SizedBox(height: 40),

                              // SUBMIT BUTTON
                              _slideInWidget(4, BlocBuilder<BillSavingBloc, BillSavingState>(
                                builder: (context, dbState) {
                                  return BlocBuilder<SmsSendBloc, SmsSendState>(
                                      builder: (context, smsState) {
                                        final isLoading = dbState is BillSavingLoading || smsState is SmsSendLoading;

                                        return SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton(
                                            onPressed: isLoading ? null : () => _submitForm(context),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: primaryColor,
                                              foregroundColor: Colors.white,
                                              padding: const EdgeInsets.symmetric(vertical: 20),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                            ),
                                            child: isLoading
                                                ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                                : const Text("Save Record", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                          ),
                                        );
                                      }
                                  );
                                },
                              )),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Color color, BuildContext context) {
    return Container(
      width: double.infinity,
      height: 270,
      decoration: BoxDecoration(
        color: color,
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [color, const Color(0xFF1F2B38)]),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const BackButton(color: Colors.white),
                  IconButton(
                    onPressed: () {
                      context.read<AuthBloc>().add(SignOutEvent());
                    },
                    icon: const Icon(Icons.logout, color: Colors.white),
                    tooltip: "Logout",
                  )
                ],
              ),

              const Spacer(),
              const Text("New Bill", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text("Track overheads and notify vendors\nin one tap.", style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 16, height: 1.4)),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(children: [Icon(icon, size: 18, color: const Color(0xFF2D3E50)), const SizedBox(width: 8), Text(title.toUpperCase(), style: const TextStyle(color: Color(0xFF2D3E50), fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.2))]);
  }

  Widget _slideInWidget(int index, Widget child) {
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(CurvedAnimation(parent: _controller, curve: Interval(index * 0.15, 1.0, curve: Curves.easeOutCubic))),
      child: FadeTransition(opacity: Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _controller, curve: Interval(index * 0.15, 1.0, curve: Curves.easeOut))), child: child),
    );
  }
}