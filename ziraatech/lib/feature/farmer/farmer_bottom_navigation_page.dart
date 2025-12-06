import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/feature/farmer/farmer_bku_page.dart';
import 'package:ziraatech/feature/farmer/farmer_company_page.dart';
import 'package:ziraatech/feature/farmer/farmer_home_page.dart';
import 'package:ziraatech/feature/farmer/farmer_product_page.dart';
import 'package:ziraatech/feature/farmer/farmer_profile_page.dart';

class FarmerBottomNavigationPage extends StatefulWidget {
  const FarmerBottomNavigationPage({super.key});

  @override
  State<FarmerBottomNavigationPage> createState() =>
      _FarmerBottomNavigationPageState();
}

class _FarmerBottomNavigationPageState
    extends State<FarmerBottomNavigationPage> {
  List<Widget> pages = const [
    FarmerHomePage(),
    FarmerProductPage(),
    FarmerBkuPage(),
    FarmerCompanyPage(),
    FarmerProfilePage(),
  ];
  ValueNotifier<int> selectedIndex = ValueNotifier(0);
  late StreamSubscription subscription;
  bool isDialogOpen = false;

  @override
  void initState() {
    super.initState();
    listenConnection();
  }

  void listenConnection() {
    subscription = Connectivity().onConnectivityChanged.listen((
      List<ConnectivityResult> result,
    ) async {
      bool hasInternet = await InternetConnectionChecker().hasConnection;

      if (!hasInternet) showNoInternetDialog();
    });
  }

  void showNoInternetDialog() {
    if (isDialogOpen) return;

    isDialogOpen = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // İkon
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: tealLow,
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  "assets/wifi.png",
                  width: 60,
                  height: 60,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 24),
              // Başlık
              Text(
                "İnternet Bağlantısı Yok",
                textAlign: TextAlign.center,
                style: GoogleFonts.interTight(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: black,
                ),
              ),
              const SizedBox(height: 12),
              // Açıklama
              Text(
                "Lütfen internet bağlantınızı kontrol edin ve tekrar deneyin.",
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: secondaryTextColor,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              // Buton
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    bool ok = await InternetConnectionChecker().hasConnection;
                    if (!mounted) return;
                    if (ok) {
                      Navigator.pop(context);
                      isDialogOpen = false;
                    } else {
                      // İnternet hala yoksa uyarı göster

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            "Hala internet bağlantısı yok",
                            style: GoogleFonts.inter(color: white),
                          ),
                          backgroundColor: red,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: teal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  icon: const Icon(
                    Icons.refresh_rounded,
                    color: white,
                    size: 20,
                  ),
                  label: Text(
                    "Tekrar Dene",
                    style: GoogleFonts.interTight(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    subscription.cancel();
    selectedIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: selectedIndex,
      builder: (context, value, child) {
        return Scaffold(
          bottomNavigationBar: NavigationBar(
            surfaceTintColor: Colors.transparent,
            indicatorColor: teal,
            backgroundColor: white,
            selectedIndex: selectedIndex.value,
            onDestinationSelected: (value) {
              selectedIndex.value = value;
            },
            destinations: [
              NavigationDestination(
                selectedIcon: Icon(CupertinoIcons.home, color: white),
                icon: Icon(CupertinoIcons.home, color: black),
                label: "",
              ),
              NavigationDestination(
                selectedIcon: Icon(CupertinoIcons.cube_box, color: white),
                icon: Icon(CupertinoIcons.cube_box, color: black),
                label: "",
              ),
              NavigationDestination(
                selectedIcon: Icon(
                  CupertinoIcons.leaf_arrow_circlepath,
                  color: white,
                ),
                icon: Icon(CupertinoIcons.leaf_arrow_circlepath, color: black),

                label: "",
              ),
              NavigationDestination(
                selectedIcon: Icon(CupertinoIcons.tag, color: white),
                icon: Icon(CupertinoIcons.tag, color: black),
                label: "",
              ),
              NavigationDestination(
                selectedIcon: Icon(CupertinoIcons.person, color: white),
                icon: Icon(CupertinoIcons.person, color: black),
                label: "",
              ),
            ],
          ),

          body: pages[value],
        );
      },
    );
  }
}
