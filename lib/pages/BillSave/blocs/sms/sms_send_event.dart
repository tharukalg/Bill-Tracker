part of 'sms_send_bloc.dart';

@immutable
sealed class SmsSendEvent {}

class SendBillDetailsSms extends SmsSendEvent {
  final String phoneNumber;
  final String inventoryItem;
  final String price;
  final DateTime date;
  final String? remark;

  SendBillDetailsSms({
    required this.phoneNumber,
    required this.inventoryItem,
    required this.price,
    required this.date,
    this.remark,
  });
}