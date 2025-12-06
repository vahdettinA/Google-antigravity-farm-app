import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/feature/splash/bloc/splash_bloc.dart';
import 'package:ziraatech/feature/splash/splash_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Supabase.initialize(
    url: dotenv.env["URL"].toString(),
    anonKey: dotenv.env["KEY"].toString(),
  );
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('tr')],
      path: 'assets/lang', // JSON dosyalarını buraya koyacağız
      fallbackLocale: const Locale('tr'),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SplashBloc(),
      child: MaterialApp(
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          progressIndicatorTheme: ProgressIndicatorThemeData(color: teal),
          scaffoldBackgroundColor: white,
          snackBarTheme: SnackBarThemeData(
            backgroundColor: black,
            contentTextStyle: TextStyle(color: white),
            behavior: SnackBarBehavior.floating,
          ),
          datePickerTheme: DatePickerThemeData(
            backgroundColor: white,
            headerBackgroundColor: teal,

            weekdayStyle: TextStyle(color: black),
          ),
        ),
        home: const SplashPage(),
      ),
    );
  }
}
