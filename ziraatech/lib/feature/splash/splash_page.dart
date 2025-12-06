import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:ziraatech/core/service/supabase_farmer_service.dart';
import 'package:ziraatech/core/utils/project_context.dart';
import 'package:ziraatech/feature/common/not_network_page.dart';
import 'package:ziraatech/feature/common/role_selection_page.dart';
import 'package:ziraatech/feature/dealer/bloc/dealer_bloc.dart';
import 'package:ziraatech/feature/dealer/dealer_bottom_navigation_page.dart';
import 'package:ziraatech/feature/dealer/dealer_login_page.dart';
import 'package:ziraatech/feature/farmer/bloc/farmer_bloc.dart';
import 'package:ziraatech/feature/farmer/farmer_bottom_navigation_page.dart';
import 'package:ziraatech/feature/farmer/farmer_login_page.dart';
import 'package:ziraatech/feature/splash/bloc/splash_bloc.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    checkNetwork();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SplashBloc>().add(CheckAuthentication());
    });
  }

  Future<void> checkNetwork() async {
    bool hasInternet = await InternetConnectionChecker().hasConnection;

    if (!hasInternet) {
      // ignore: use_build_context_synchronously
      context.navigateRemoveUntil(const NotNetworkPage());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashBloc, SplashState>(
      listener: (context, state) {
        if (state is Authenticated) {
          if (state.role == 'farmer') {
            context.navigateRemoveUntil(
              BlocProvider(
                create: (context) =>
                    FarmerBloc(SupabaseFarmerService())
                      ..add(FetchFarmerData(state.user.id)),
                child: const FarmerBottomNavigationPage(),
              ),
            );
          } else if (state.role == 'dealer') {
            context.navigateRemoveUntil(
              BlocProvider(
                create: (context) =>
                    DealerBloc()..add(DealerLoad(state.user.id)),
                child: const DealerBottomNavigationPage(),
              ),
            );
          }
        } else if (state is Unauthenticated) {
          context.navigateRemoveUntil(const RoleSelectionPage());
        } else if (state is AuthenticationFailure) {
          if (state.role == 'farmer') {
            context.navigateRemoveUntil(const FarmerLoginPage());
          } else if (state.role == 'dealer') {
            context.navigateRemoveUntil(const DealerLoginPage());
          }
        }
      },
      child: const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 20),
              Text('Yükleniyor...'),
            ],
          ),
        ),
      ),
    );
  }
}
