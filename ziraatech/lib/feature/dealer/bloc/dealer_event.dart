part of 'dealer_bloc.dart';

abstract class DealerEvent {}

class DealerLoad extends DealerEvent {
  final String dealerId;

  DealerLoad(this.dealerId);
}
