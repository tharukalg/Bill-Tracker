import 'package:bill_tracker/pages/Admin/blocs/admin_bloc.dart'; // Import your Bloc
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class InventoryEntryTab extends StatefulWidget {
  const InventoryEntryTab({super.key});

  @override
  State<InventoryEntryTab> createState() => _InventoryEntryTabState();
}

class _InventoryEntryTabState extends State<InventoryEntryTab> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: const Interval(0.0, 0.6, curve: Curves.easeOut)),
    );

    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: const Interval(0.0, 0.6, curve: Curves.easeOutQuart)),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nameController.dispose();
    _descController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  void _submitInventory() {
    if (_formKey.currentState!.validate()) {
      FocusScope.of(context).unfocus(); // Hide Keyboard

      // Dispatch Event to Bloc
      context.read<AdminBloc>().add(
        AddInventoryItemEvent(
          name: _nameController.text.trim(),
          description: _descController.text.trim(),
          quantity: _qtyController.text.trim(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // BlocConsumer listens to state changes AND builds UI
    return BlocConsumer<AdminBloc, AdminState>(
      listener: (context, state) {
        if (state is InventoryOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Inventory '${_nameController.text}' Saved Successfully!"),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
          // Clear form on success
          _nameController.clear();
          _descController.clear();
          _qtyController.clear();
        } else if (state is AdminError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        final bool isLoading = state is AdminLoading;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blueGrey.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2D3E50).withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.inventory_2_outlined, size: 40, color: Color(0xFF2D3E50)),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            "Add Inventory",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D3E50),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Enter item details below",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                          ),
                          const SizedBox(height: 32),
                          _buildAnimatedField(
                            delay: 200,
                            child: TextFormField(
                              controller: _nameController,
                              decoration: _inputDecoration("Item Name", Icons.label_outline),
                              validator: (val) => val == null || val.isEmpty ? "Required" : null,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildAnimatedField(
                            delay: 400,
                            child: TextFormField(
                              controller: _descController,
                              decoration: _inputDecoration("Description", Icons.description_outlined),
                              maxLines: 2,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildAnimatedField(
                            delay: 600,
                            child: TextFormField(
                              controller: _qtyController,
                              decoration: _inputDecoration("Quantity", Icons.numbers),
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              validator: (val) => val == null || val.isEmpty ? "Required" : null,
                            ),
                          ),
                          const SizedBox(height: 32),
                          _buildAnimatedField(
                            delay: 800,
                            child: SizedBox(
                              height: 54,
                              child: ElevatedButton(
                                onPressed: isLoading ? null : _submitInventory,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2D3E50),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  elevation: 5,
                                  shadowColor: const Color(0xFF2D3E50).withOpacity(0.3),
                                ),
                                child: isLoading
                                    ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                )
                                    : const Text(
                                  "Create Item",
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedField({required int delay, required Widget child}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 800 + delay),
      curve: Curves.easeOut,
      builder: (context, value, _) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 20),
            child: child,
          ),
        );
      },
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      hintText: "Enter $label",
      prefixIcon: Icon(icon, color: Colors.blueGrey),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF2D3E50), width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
    );
  }
}