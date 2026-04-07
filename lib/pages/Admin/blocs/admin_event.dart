part of 'admin_bloc.dart';

@immutable
abstract class AdminEvent {}

class FetchBillsEvent extends AdminEvent {}

class AddInventoryItemEvent extends AdminEvent {
  final String name;
  final String description;
  final String quantity;

  AddInventoryItemEvent({
    required this.name,
    required this.description,
    required this.quantity,
  });
}