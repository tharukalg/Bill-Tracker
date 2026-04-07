import 'package:bill_tracker/Core/config/supabaseService.dart';
import 'package:bill_tracker/locator.dart';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'bill_saving_event.dart';
part 'bill_saving_state.dart';

class BillSavingBloc extends Bloc<BillSavingEvent, BillSavingState> {
  SupabaseService get _supabase => lc<SupabaseService>();

  BillSavingBloc() : super(BillSavingInitial()) {
    on<SaveBillToDb>(_onSaveBillToDb);
    on<SearchInventory>(_onSearchInventory);
  }

  // --- SAVE LOGIC ---
  Future<void> _onSaveBillToDb(
      SaveBillToDb event,
      Emitter<BillSavingState> emit,
      ) async {
    emit(BillSavingLoading());

    try {
      final user = _supabase.client.auth.currentUser;
      if (user == null) {
        emit(BillSavingFailure("User not logged in. Cannot save record."));
        return;
      }

      await _supabase.client.from('bills').insert({
        'user_id': user.id,
        'inventory_item': event.inventoryItem,
        'amount': event.amount,
        'bill_date': event.date.toIso8601String(),
        'contact_number': event.contactNumber,
        'remark': event.remark,
      });

      emit(BillSavingSuccess("Record saved successfully"));
    } catch (e) {
      emit(BillSavingFailure("Database Error: ${e.toString()}"));
    }
  }

  // --- NEW: SEARCH LOGIC ---
  Future<void> _onSearchInventory(
      SearchInventory event,
      Emitter<BillSavingState> emit,
      ) async {
    // If query is empty, we don't emit anything or emit empty list
    if (event.query.isEmpty) {
      emit(InventorySearchLoaded([]));
      return;
    }

    try {
      // Fetch items from Supabase 'inventory_items' table matching the name
      final response = await _supabase.client
          .from('inventory_items')
          .select('name')
          .ilike('name', '%${event.query}%') // Case-insensitive partial match
          .limit(5); // Limit results to top 5

      final List<dynamic> data = response as List<dynamic>;
      final List<String> items = data.map((e) => e['name'] as String).toList();

      // Emit specific search state
      emit(InventorySearchLoaded(items));

    } catch (e) {
      // On search error, we can just emit an empty list so the dropdown doesn't break
      print("Search error: $e");
      emit(InventorySearchLoaded([]));
    }
  }
}