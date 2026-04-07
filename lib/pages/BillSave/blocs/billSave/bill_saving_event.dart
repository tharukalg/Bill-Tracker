part of 'bill_saving_bloc.dart';

@immutable
sealed class BillSavingEvent {}

// Existing Event
class SaveBillToDb extends BillSavingEvent {
  final String inventoryItem;
  final double amount;
  final DateTime date;
  final String contactNumber;
  final String? remark;

  SaveBillToDb({
    required this.inventoryItem,
    required this.amount,
    required this.date,
    required this.contactNumber,
    this.remark,
  });
}

// NEW: Event for searching inventory
class SearchInventory extends BillSavingEvent {
  final String query;
  SearchInventory(this.query);
}