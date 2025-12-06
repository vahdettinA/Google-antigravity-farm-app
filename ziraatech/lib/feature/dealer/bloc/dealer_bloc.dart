import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ziraatech/core/model/dealer_model.dart';
import 'package:ziraatech/core/service/supabase_dealer_service.dart';
part 'dealer_event.dart';
part 'dealer_state.dart';

class DealerBloc extends Bloc<DealerEvent, DealerState> {
  final SupabaseDealerService _dealerService = SupabaseDealerService();

  DealerBloc() : super(DealerInitial()) {
    on<DealerLoad>((event, emit) async {
      emit(DealerLoading());
      try {
        final dealer = await _dealerService.getDealer();
        if (dealer != null) {
          emit(DealerLoaded(dealer));
        } else {
          emit(DealerError());
        }
      } catch (e) {
        emit(DealerError());
      }
    });
  }
}
