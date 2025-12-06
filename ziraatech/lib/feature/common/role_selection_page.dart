import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/utils/project_context.dart';
import 'package:ziraatech/feature/dealer/dealer_login_page.dart';
import 'package:ziraatech/feature/farmer/farmer_login_page.dart';

class RoleSelectionPage extends StatefulWidget {
  const RoleSelectionPage({super.key});

  @override
  State<RoleSelectionPage> createState() => _RoleSelectionPageState();
}

class _RoleSelectionPageState extends State<RoleSelectionPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(elevation: 0, backgroundColor: white),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                spacing: 24,
                children: [
                  SizedBox(
                    height: 200,
                    width: 200,
                    child: Image.asset("assets/bg2.png", fit: BoxFit.cover),
                  ),

                  Text(
                    "Hesap türünüzü seçin",
                    style: GoogleFonts.inter(
                      textStyle: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(color: textGrey),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Column(
                  spacing: 16,
                  children: [
                    SizedBox(
                      height: 64,
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          overlayColor: Colors.transparent,
                          backgroundColor: teal,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () {
                          context.navigateTo(const FarmerLoginPage());
                        },
                        icon: Icon(Icons.eco_outlined, color: white, size: 24),
                        label: Text(
                          "Çiftçi Girişi",
                          style: GoogleFonts.interTight(
                            textStyle: Theme.of(
                              context,
                            ).textTheme.titleMedium?.copyWith(color: white),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 64,
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          overlayColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(width: 1, color: teal),
                          ),
                          backgroundColor: white,
                        ),
                        onPressed: () {
                          context.navigateTo(const DealerLoginPage());
                        },
                        icon: Icon(Icons.storefront, color: teal, size: 24),
                        label: Text(
                          "Bayi Girişi",
                          style: GoogleFonts.interTight(
                            textStyle: Theme.of(
                              context,
                            ).textTheme.titleMedium?.copyWith(color: teal),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
