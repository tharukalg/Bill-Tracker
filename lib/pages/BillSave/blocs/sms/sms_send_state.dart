part of 'sms_send_bloc.dart';

@immutable
sealed class SmsSendState {}

final class SmsSendInitial extends SmsSendState {}

final class SmsSendLoading extends SmsSendState {}

final class SmsSendSuccess extends SmsSendState {
  final String message;
  SmsSendSuccess(this.message);
}

final class SmsSendFailure extends SmsSendState {
  final String error;
  SmsSendFailure(this.error);
}