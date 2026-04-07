// lib/blocs/auth/auth_event.dart
part of 'auth_bloc.dart';

@immutable
sealed class AuthEvent {}

final class CheckAuthStatusEvent extends AuthEvent {}

final class SignInWithEmailEvent extends AuthEvent {
  final String email;
  final String password;

  SignInWithEmailEvent({required this.email, required this.password});
}

final class SignUpWithEmailEvent extends AuthEvent {
  final String email;
  final String password;

  SignUpWithEmailEvent({required this.email, required this.password});
}



final class SignOutEvent extends AuthEvent {}