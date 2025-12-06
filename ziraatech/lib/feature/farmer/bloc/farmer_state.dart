part of 'farmer_bloc.dart';

abstract class FarmerState {}

class FarmerInitial extends FarmerState {}

class FarmerLoading extends FarmerState {}

class FarmerLoaded extends FarmerState {
  final FarmerModel farmer;
  FarmerLoaded(this.farmer);
}

class FarmerError extends FarmerState {
  final String message;
  FarmerError(this.message);
}
