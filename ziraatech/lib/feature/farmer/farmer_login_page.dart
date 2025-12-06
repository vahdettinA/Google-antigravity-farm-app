import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/model/response_model.dart';
import 'package:ziraatech/core/service/supabase_farmer_service.dart';
import 'package:ziraatech/core/utils/project_context.dart';
import 'package:ziraatech/feature/farmer/bloc/farmer_bloc.dart';
import 'package:ziraatech/feature/farmer/farmer_bottom_navigation_page.dart';
import 'package:ziraatech/feature/farmer/farmer_register_complete_page.dart';
import 'package:ziraatech/feature/farmer/farmer_register_page.dart';
import 'package:kartal/kartal.dart';

class FarmerLoginPage extends HookWidget {
  const FarmerLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final obsCureText = useState(true);
    final emailNode = useFocusNode();
    final passwordNode = useFocusNode();
    final emailController = useTextEditingController();
    final passwordController = useTextEditingController();

    return Scaffold(
      appBar: AppBar(elevation: 0, backgroundColor: white),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 32),
          child: SingleChildScrollView(
            physics: context.general.isKeyBoardOpen
                ? AlwaysScrollableScrollPhysics()
                : NeverScrollableScrollPhysics(),
            child: Column(
              spacing: 48,
              children: [
                SizedBox(
                  height: 150,
                  width: 150,
                  child: Image.asset("assets/bg2.png", fit: BoxFit.cover),
                ),
                Text(
                  "Giriş",
                  style: GoogleFonts.interTight(
                    textStyle: Theme.of(
                      context,
                    ).textTheme.headlineSmall?.copyWith(color: black),
                  ),
                ),
                Column(
                  spacing: 16,
                  children: [
                    TextField(
                      keyboardType: TextInputType.emailAddress,
                      focusNode: emailNode,
                      controller: emailController,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (value) {
                        FocusScope.of(context).requestFocus(passwordNode);
                      },
                      cursorColor: teal,
                      style: GoogleFonts.inter(
                        textStyle: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(
                              color: black,
                              fontWeight: FontWeight.w400,
                            ),
                      ),
                      decoration: InputDecoration(
                        hintText: "E-posta adresinizi girin",
                        fillColor: white,
                        filled: true,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(width: 1, color: borderGrey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            width: 1,
                            color: Color(0xffe0e0e0),
                          ),
                        ),
                      ),
                    ),
                    TextField(
                      keyboardType: TextInputType.number,
                      focusNode: passwordNode,
                      controller: passwordController,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (value) {
                        FocusScope.of(context).unfocus();
                      },
                      obscureText: obsCureText.value,
                      cursorColor: teal,
                      style: GoogleFonts.inter(
                        textStyle: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(
                              color: black,
                              fontWeight: FontWeight.w400,
                            ),
                      ),
                      decoration: InputDecoration(
                        hintText: "Şifrenizi girin",
                        fillColor: white,
                        filled: true,
                        suffixIcon: IconButton(
                          onPressed: () {
                            obsCureText.value = !obsCureText.value;
                          },
                          icon: AnimatedCrossFade(
                            firstChild: Icon(Icons.visibility_off_outlined),
                            secondChild: Icon(Icons.visibility_outlined),
                            crossFadeState: obsCureText.value
                                ? CrossFadeState.showFirst
                                : CrossFadeState.showSecond,
                            duration: Duration(milliseconds: 300),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(width: 1, color: borderGrey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            width: 1,
                            color: Color(0xffe0e0e0),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Column(
                  spacing: 16,
                  children: [
                    SizedBox(
                      height: 64,
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: teal,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () async {
                          final service = SupabaseFarmerService();
                          // 1. Sign in
                          ResponseModel<User> response = await service.signIn(
                            emailController.text.trim(),
                            passwordController.text.trim(),
                          );

                          if (response.data != null && context.mounted) {
                            // 2. Check if user is a farmer
                            final isFarmer = await service.isFarmer(
                              response.data!.id,
                            );

                            if (isFarmer) {
                              // 3. User is a farmer, proceed with login
                              // Save role for future sessions
                              final prefs =
                                  await SharedPreferences.getInstance();
                              await prefs.setString('role', 'farmer');

                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(response.message),
                                    duration: const Duration(seconds: 1),
                                  ),
                                );

                                // 4. Navigate with BlocProvider
                                context.navigateRemoveUntil(
                                  BlocProvider(
                                    create: (context) => FarmerBloc(
                                      SupabaseFarmerService(),
                                    )..add(FetchFarmerData(response.data!.id)),
                                    child: const FarmerBottomNavigationPage(),
                                  ),
                                );
                              }
                            } else {
                              // Check if user is a dealer
                              final isDealer = await service.isDealer(
                                response.data!.id,
                              );

                              if (isDealer) {
                                // User is a dealer, sign them out
                                await service.signOut();

                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Siz bayisiniz, bayi hesabı ile giriş yapın",
                                      ),
                                      duration: Duration(seconds: 1),
                                    ),
                                  );
                                }
                              } else {
                                // User is neither farmer nor dealer (incomplete profile)
                                if (context.mounted) {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      backgroundColor: white,
                                      title: Text(
                                        "Profil Tamamlanmadı",
                                        style: GoogleFonts.interTight(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      content: Text(
                                        "Profiliniz tamamlanmamış. Lütfen devam etmek için profilinizi tamamlayın.",
                                        style: GoogleFonts.inter(),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(context);
                                            context.navigateTo(
                                              FarmerRegisterCompletePage(
                                                id: response.data!.id,
                                              ),
                                            );
                                          },
                                          child: Text(
                                            "Tamamla",
                                            style: GoogleFonts.interTight(
                                              color: teal,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                              }
                            }
                          } else if (context.mounted) {
                            // Handle failed sign in
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(response.message),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          }
                        },
                        child: Text(
                          "Giriş",
                          style: GoogleFonts.interTight(
                            textStyle: Theme.of(
                              context,
                            ).textTheme.titleMedium?.copyWith(color: white),
                          ),
                        ),
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        overlayColor: Colors.transparent,
                      ),
                      onPressed: () {
                        context.navigateTo(const FarmerRegisterPage());
                      },
                      child: Text(
                        "Kayıt ol",
                        style: GoogleFonts.interTight(
                          textStyle: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                color: black,
                                decoration: TextDecoration.underline,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
