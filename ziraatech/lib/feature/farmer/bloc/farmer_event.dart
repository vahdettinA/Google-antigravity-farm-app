part of 'farmer_bloc.dart';

abstract class FarmerEvent {}

class FetchFarmerData extends FarmerEvent {
  final String userId;
  FetchFarmerData(this.userId);
}
