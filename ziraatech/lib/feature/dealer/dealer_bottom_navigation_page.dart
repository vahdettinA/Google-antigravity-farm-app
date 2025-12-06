import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/feature/dealer/dealer_campaign_page.dart';
import 'package:ziraatech/feature/dealer/dealer_order_page.dart';
import 'package:ziraatech/feature/dealer/dealer_product_page.dart';
import 'package:ziraatech/feature/dealer/dealer_profile_page.dart';
import 'package:ziraatech/feature/dealer/dealer_report_page.dart';

class DealerBottomNavigationPage extends StatefulWidget {
  const DealerBottomNavigationPage({super.key});

  @override
  State<DealerBottomNavigationPage> createState() =>
      _DealerBottomNavigationPageState();
}

class _DealerBottomNavigationPageState
    extends State<DealerBottomNavigationPage> {
  List<Widget> pages = const [
    DealerOrderPage(),
    DealerProductPage(),
    DealerCampaignPage(),
    DealerReportPage(),
    DealerProfilePage(),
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
            labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
            destinations: [
              NavigationDestination(
                selectedIcon: Icon(Icons.receipt_long, color: white),
                icon: Icon(Icons.receipt_long_outlined, color: black),
                label: "",
              ),
              NavigationDestination(
                selectedIcon: Icon(CupertinoIcons.cube_box, color: white),
                icon: Icon(CupertinoIcons.cube_box, color: black),
                label: "",
              ),
              NavigationDestination(
                selectedIcon: Icon(Icons.campaign, color: white),
                icon: Icon(Icons.campaign_outlined, color: black),
                label: "",
              ),
              NavigationDestination(
                selectedIcon: Icon(Icons.analytics, color: white),
                icon: Icon(Icons.analytics_outlined, color: black),
                label: "",
              ),
              NavigationDestination(
                selectedIcon: Icon(CupertinoIcons.person_fill, color: white),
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
