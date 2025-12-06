import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/model/response_model.dart';
import 'package:ziraatech/core/service/supabase_farmer_service.dart';
import 'package:ziraatech/core/utils/project_context.dart';
import 'package:ziraatech/feature/farmer/farmer_register_complete_page.dart';

class FarmerRegisterPage extends HookWidget {
  const FarmerRegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final obsCureText = useState(true);
    final emailNode = useFocusNode();
    final passwordNode = useFocusNode();
    final emailController = useTextEditingController();
    final passwordController = useTextEditingController();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 32),
          child: Column(
            spacing: 48,
            children: [
              SizedBox(
                height: 150,
                width: 150,
                child: Image.asset("assets/bg2.png", fit: BoxFit.cover),
              ),
              Text(
                "Kayıt Ol",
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
                    focusNode: emailNode,
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (value) {
                      FocusScope.of(context).requestFocus(passwordNode);
                    },
                    cursorColor: teal,
                    style: GoogleFonts.inter(
                      textStyle: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(color: black, fontWeight: FontWeight.w400),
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
                          ?.copyWith(color: black, fontWeight: FontWeight.w400),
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
                        final email = emailController.text.trim();
                        final password = passwordController.text.trim();

                        if (email.isEmpty || password.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('E-posta ve şifre boş olamaz!'),
                            ),
                          );
                          return;
                        }
                        ResponseModel<User> response =
                            await SupabaseFarmerService().signUp(
                              email,
                              password,
                            );
                        if (context.mounted) {
                          if (response.data != null) {
                            // Kayıt başarılı, e-posta doğrulama sayfasına yönlendir
                            context.navigateTo(
                              FarmerRegisterCompletePage(id: response.data!.id),
                            );
                          } else {
                            // Hata veya kullanıcı zaten kayıtlı
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(response.message),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          }
                        }
                      },

                      child: Text(
                        "Kayıt Ol",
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
                      context.navigatePop();
                    },
                    child: Text(
                      "Hesabın var mı? Giriş yap",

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
    );
  }
}
