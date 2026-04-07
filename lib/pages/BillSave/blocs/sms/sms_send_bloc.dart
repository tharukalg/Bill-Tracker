import 'dart:async';
import 'package:another_telephony/telephony.dart';
import 'package:bloc/bloc.dart';
import 'package:intl/intl.dart';
import 'package:meta/meta.dart';




part 'sms_send_event.dart';
part 'sms_send_state.dart';

class SmsSendBloc extends Bloc<SmsSendEvent, SmsSendState> {
  final Telephony _telephony = Telephony.instance;

  SmsSendBloc() : super(SmsSendInitial()) {
    on<SendBillDetailsSms>(_onSendBillDetails);
  }

  Future<void> _onSendBillDetails(
      SendBillDetailsSms event,
      Emitter<SmsSendState> emit,
      ) async {
    emit(SmsSendLoading());

    try {
      
      
      bool? permissionsGranted = await _telephony.requestPhoneAndSmsPermissions;

      if (permissionsGranted != true) {
        emit(SmsSendFailure("SMS permissions were denied. Cannot send receipt."));
        return;
      }

      final formattedDate = DateFormat('MMM dd, yyyy').format(event.date);
      final StringBuffer messageBuffer = StringBuffer();

      messageBuffer.writeln("BILL RECEIPT");
      messageBuffer.writeln("----------------");
      messageBuffer.writeln("Item: ${event.inventoryItem}");
      messageBuffer.writeln("Date: $formattedDate");
      messageBuffer.writeln("Amount: Rs ${event.price}");

      if (event.remark != null && event.remark!.isNotEmpty) {
        messageBuffer.writeln("Note: ${event.remark}");
      }

      messageBuffer.writeln("----------------");
      messageBuffer.writeln("Saved via BillTracker App");

      
      final String cleanPhone = event.phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');

      if (cleanPhone.isEmpty) {
        emit(SmsSendFailure("Invalid phone number"));
        return;
      }

      await _telephony.sendSms(
          to: cleanPhone,
          message: messageBuffer.toString(),
          statusListener: (SendStatus status) {
            
            print("SMS Status Update: $status");
          }
      );

      emit(SmsSendSuccess("Receipt sent to $cleanPhone"));

    } catch (e) {
      emit(SmsSendFailure("Failed to send SMS: $e"));
    }
  }
}