import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/service/supabase_farmer_service.dart';
import 'package:ziraatech/core/utils/project_context.dart';
import 'package:ziraatech/feature/dealer/bloc/dealer_bloc.dart';
import 'package:ziraatech/feature/dealer/dealer_bottom_navigation_page.dart';
import 'package:kartal/kartal.dart';

class DealerLoginPage extends HookWidget {
  const DealerLoginPage({super.key});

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
                SizedBox(
                  height: 64,
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      overlayColor: Colors.transparent,
                      backgroundColor: teal,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () async {
                      final service = SupabaseFarmerService();
                      final response = await service.signIn(
                        emailController.text.trim(),
                        passwordController.text.trim(),
                      );

                      if (response.data != null && context.mounted) {
                        // Check if user is a dealer
                        final isDealer = await service.isDealer(
                          response.data!.id,
                        );

                        if (!isDealer) {
                          // User is not a dealer, sign them out
                          await service.signOut();

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Siz çiftçisiniz, çiftçi hesabı ile giriş yapın",
                                ),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          }
                          return;
                        }

                        // User is a dealer, proceed with login
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setString('role', 'dealer');
                        await prefs.setString(
                          'email',
                          emailController.text.trim(),
                        );
                        await prefs.setString(
                          'password',
                          passwordController.text.trim(),
                        );

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(response.message),
                              duration: const Duration(seconds: 1),
                              backgroundColor: black,
                            ),
                          );
                          context.navigateRemoveUntil(
                            BlocProvider(
                              create: (context) =>
                                  DealerBloc()
                                    ..add(DealerLoad(response.data!.id)),
                              child: const DealerBottomNavigationPage(),
                            ),
                          );
                        }
                      } else {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(response.message),
                              duration: const Duration(seconds: 1),
                              backgroundColor: black,
                            ),
                          );
                        }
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
