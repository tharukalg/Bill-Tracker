part of 'bill_saving_bloc.dart';

@immutable
sealed class BillSavingState {}

final class BillSavingInitial extends BillSavingState {}

final class BillSavingLoading extends BillSavingState {}

final class BillSavingSuccess extends BillSavingState {
  final String message;
  BillSavingSuccess(this.message);
}

final class BillSavingFailure extends BillSavingState {
  final String error;
  BillSavingFailure(this.error);
}

// NEW: State for search results
final class InventorySearchLoaded extends BillSavingState {
  final List<String> items;
  InventorySearchLoaded(this.items);
}