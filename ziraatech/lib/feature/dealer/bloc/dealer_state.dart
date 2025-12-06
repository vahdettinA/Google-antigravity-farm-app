part of 'dealer_bloc.dart';

abstract class DealerState {}

class DealerInitial extends DealerState {}

class DealerLoading extends DealerState {}

class DealerLoaded extends DealerState {
  final DealerModel dealer;

  DealerLoaded(this.dealer);
}

class DealerError extends DealerState {}
