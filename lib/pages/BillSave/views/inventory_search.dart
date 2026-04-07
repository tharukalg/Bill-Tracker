import 'dart:async';
import 'package:bill_tracker/pages/BillSave/blocs/billSave/bill_saving_bloc.dart'; // Import BillSavingBloc
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class InventorySearch extends StatefulWidget {
  final Function(String) onItemSelected;
  const InventorySearch({super.key, required this.onItemSelected});

  @override
  State<InventorySearch> createState() => _InventorySearchState();
}

class _InventorySearchState extends State<InventorySearch> {
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;
  bool _showDropdown = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        // Small delay to allow tap on list item before hiding
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) setState(() => _showDropdown = false);
        });
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _focusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    // 1. Immediately update parent (allows custom inputs)
    widget.onItemSelected(query);

    if (query.isEmpty) {
      setState(() => _showDropdown = false);
      return;
    }

    setState(() => _showDropdown = true);

    // 2. Debounce API call to BillSavingBloc
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      context.read<BillSavingBloc>().add(SearchInventory(query));
    });
  }

  void _selectItem(String item) {
    _searchCtrl.text = item;
    widget.onItemSelected(item);
    setState(() => _showDropdown = false);
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 8),
          child: Text("Inventory Item", style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey)),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_showDropdown ? 0.1 : 0.05),
                blurRadius: _showDropdown ? 20 : 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _searchCtrl,
                focusNode: _focusNode,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: "Search or enter new item...",
                  prefixIcon: const Icon(Icons.search, color: Color(0xFF2D3E50)),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () {
                      _searchCtrl.clear();
                      _onSearchChanged('');
                    },
                  )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(16),
                ),
              ),
              if (_showDropdown)
                BlocBuilder<BillSavingBloc, BillSavingState>(
                  // Only rebuild if it's a search result
                  buildWhen: (previous, current) => current is InventorySearchLoaded,
                  builder: (context, state) {
                    if (state is InventorySearchLoaded) {
                      final items = state.items;

                      if (items.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            "No saved items found. You can add '${_searchCtrl.text}'",
                            style: const TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        );
                      }

                      return Container(
                        constraints: const BoxConstraints(maxHeight: 200),
                        child: ListView.separated(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: items.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            return ListTile(
                              dense: true,
                              title: Text(items[index]),
                              onTap: () => _selectItem(items[index]),
                            );
                          },
                        ),
                      );
                    }
                    // Show loading if needed, or nothing
                    return const SizedBox.shrink();
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}