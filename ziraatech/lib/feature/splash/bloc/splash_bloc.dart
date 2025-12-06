import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ziraatech/core/service/supabase_farmer_service.dart';

part 'splash_event.dart';
part 'splash_state.dart';

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  final SupabaseFarmerService farmerService = SupabaseFarmerService();

  SplashBloc() : super(SplashInitial()) {
    on<CheckAuthentication>((event, emit) async {
      emit(SplashLoading());
      await Future.delayed(
        const Duration(seconds: 1),
      ); // Simulate a delay for splash screen

      final prefs = await SharedPreferences.getInstance();
      final role = prefs.getString('role');

      // More secure: Rely on Supabase's session management
      final currentUser = Supabase.instance.client.auth.currentUser;

      if (role != null && currentUser != null) {
        emit(Authenticated(role: role, user: currentUser));
      } else {
        // No stored credentials or active session
        emit(Unauthenticated());
      }
    });
  }
}
