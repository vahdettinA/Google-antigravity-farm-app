part of 'splash_bloc.dart';

abstract class SplashState {}

class SplashInitial extends SplashState {}

class SplashLoading extends SplashState {}

class Authenticated extends SplashState {
  final String role;
  final User user;

  Authenticated({required this.role, required this.user});
}

class Unauthenticated extends SplashState {}

class AuthenticationFailure extends SplashState {
  final String role;
  AuthenticationFailure({required this.role});
}
