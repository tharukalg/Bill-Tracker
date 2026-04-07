import 'package:bill_tracker/Core/config/supabaseService.dart';
import 'package:bill_tracker/locator.dart';
import 'package:bill_tracker/model/bill_model.dart';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'admin_event.dart';
part 'admin_state.dart';

class AdminBloc extends Bloc<AdminEvent, AdminState> {
  SupabaseService get _supabase => lc<SupabaseService>();

  AdminBloc() : super(AdminInitial()) {
    on<FetchBillsEvent>(_onFetchBills);
    on<AddInventoryItemEvent>(_onAddInventoryItem);
  }

  Future<void> _onFetchBills(
      FetchBillsEvent event,
      Emitter<AdminState> emit,
      ) async {
    emit(AdminLoading());
    try {
      final response = await _supabase.client
          .from('bills')
          .select()
          .order('bill_date', ascending: false);

      final List<dynamic> data = response as List<dynamic>;
      print("------------ FETCHED DATA ------------");
      for (var item in data) {
        print(item); // This prints the full Map (key: value) for each bill
      }
      print("--------------------------------------");
      // --- CHANGE ENDS HERE ---
      final bills = data.map((json) => BillModel.fromJson(json as Map<String, dynamic>)).toList();

      if (bills.isEmpty) {
        emit(AdminEmpty());
      } else {
        emit(AdminLoaded(bills: bills));
      }
    } catch (e) {
      emit(AdminError(message: "Failed to load bills: ${e.toString()}"));
    }
  }

  Future<void> _onAddInventoryItem(
      AddInventoryItemEvent event,
      Emitter<AdminState> emit,
      ) async {
    
    emit(AdminLoading());

    try {
      final updates = {
        'name': event.name,
        'description': event.description,
        'quantity': int.parse(event.quantity), 
        'created_at': DateTime.now().toIso8601String(),
      };

      await _supabase.client.from('inventory_items').insert(updates);
      emit(InventoryOperationSuccess());
      add(FetchBillsEvent());
    } catch (e) {
      emit(AdminError(message: "Failed to save item: ${e.toString()}"));
    }
  }
}