import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/utils/project_context.dart';
import 'package:ziraatech/feature/splash/splash_page.dart';

class NotNetworkPage extends StatelessWidget {
  const NotNetworkPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surfaceColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // İkon Container
                Container(
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: blackLow,
                        blurRadius: 30,
                        offset: const Offset(0, 15),
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/wifi.png',
                    width: 120,
                    height: 120,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 40),
                // Başlık
                Text(
                  "İnternete Bağlanılamadı",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.interTight(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: black,
                  ),
                ),
                const SizedBox(height: 16),
                // Açıklama metni
                Text(
                  "Lütfen internet bağlantınızı kontrol edin ve tekrar deneyin.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    color: secondaryTextColor,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 40),
                // Tekrar dene butonu
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      // Loading göster
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => const Center(
                          child: CircularProgressIndicator(color: teal),
                        ),
                      );

                      // İnternet kontrolü
                      bool hasInternet =
                          await InternetConnectionChecker().hasConnection;

                      if (context.mounted) {
                        Navigator.pop(context); // Loading'i kapat

                        if (hasInternet) {
                          // İnternet varsa SplashPage'e git
                          context.navigateRemoveUntil(const SplashPage());
                        } else {
                          // İnternet yoksa uyarı göster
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
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: teal,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: white,
                      size: 24,
                    ),
                    label: Text(
                      "Tekrar Dene",
                      style: GoogleFonts.interTight(
                        fontSize: 16,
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
      ),
    );
  }
}
