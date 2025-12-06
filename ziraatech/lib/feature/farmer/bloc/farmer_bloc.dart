import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ziraatech/core/model/farmer_model.dart';
import 'package:ziraatech/core/service/supabase_farmer_service.dart';

part 'farmer_event.dart';
part 'farmer_state.dart';

class FarmerBloc extends Bloc<FarmerEvent, FarmerState> {
  final SupabaseFarmerService _farmerService;

  FarmerBloc(this._farmerService) : super(FarmerInitial()) {
    on<FetchFarmerData>((event, emit) async {
      emit(FarmerLoading());
      try {
        final farmer = await _farmerService.getFarmer(event.userId);
        if (farmer != null) {
          emit(FarmerLoaded(farmer));
        } else {
          emit(FarmerError('Farmer not found for ID: ${event.userId}'));
        }
      } catch (e) {
        emit(FarmerError('Failed to fetch farmer data: ${e.toString()}'));
      }
    });
  }
}
