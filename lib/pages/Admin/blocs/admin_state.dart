part of 'admin_bloc.dart';

@immutable
abstract class AdminState {}

class AdminInitial extends AdminState {}

class AdminLoading extends AdminState {}

class AdminLoaded extends AdminState {
  final List<BillModel> bills;
  AdminLoaded({required this.bills});
}

class AdminEmpty extends AdminState {}

class AdminError extends AdminState {
  final String message;
  AdminError({required this.message});
}

// New state to indicate the Inventory item was saved successfully
class InventoryOperationSuccess extends AdminState {}