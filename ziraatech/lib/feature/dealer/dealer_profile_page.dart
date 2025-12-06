import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/service/supabase_dealer_service.dart';
import 'package:ziraatech/core/utils/project_context.dart';
import 'package:ziraatech/feature/common/role_selection_page.dart';
import 'package:ziraatech/feature/dealer/bloc/dealer_bloc.dart';
import 'package:ziraatech/feature/dealer/dealer_farmer_page.dart';

class DealerProfilePage extends StatefulWidget {
  const DealerProfilePage({super.key});

  @override
  State<DealerProfilePage> createState() => _DealerProfilePageState();
}

class _DealerProfilePageState extends State<DealerProfilePage> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DealerBloc, DealerState>(
      builder: (context, state) {
        if (state is DealerLoaded) {
          return Scaffold(
            backgroundColor: surfaceColor,
            body: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        height: 260,
                        padding: EdgeInsets.only(
                          top: MediaQuery.of(context).padding.top,
                        ),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [teal, dotColor],
                          ),
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(0),
                            bottomRight: Radius.circular(0),
                          ),
                        ),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 16,
                              ),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "Profilim",
                                  style: GoogleFonts.interTight(
                                    textStyle: Theme.of(
                                      context,
                                    ).textTheme.headlineSmall,
                                    fontWeight: FontWeight.bold,
                                    color: white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 16,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: dotColor,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: blackLow,
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: white,
                                          width: 2,
                                        ),
                                      ),
                                      child: CircleAvatar(
                                        radius: 36,
                                        backgroundColor: white,
                                        backgroundImage: NetworkImage(
                                          'https://ui-avatars.com/api/?name=${Uri.encodeComponent(state.dealer.name.isNotEmpty ? state.dealer.name : 'Bayi')}&background=2A9C8E&color=fff&size=200',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            state.dealer.dealerName.isNotEmpty
                                                ? state.dealer.dealerName
                                                : (state.dealer.name.isNotEmpty
                                                      ? state.dealer.name
                                                      : 'Bayi'),
                                            style: GoogleFonts.interTight(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w700,
                                              color: white,
                                              letterSpacing: 0.5,
                                              shadows: [
                                                Shadow(
                                                  color: blackSemiMedium,
                                                  offset: const Offset(0, 1),
                                                  blurRadius: 2,
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            "${state.dealer.name.isNotEmpty ? state.dealer.name : ''} ${state.dealer.sureName.isNotEmpty ? state.dealer.sureName : ''}"
                                                    .trim()
                                                    .isNotEmpty
                                                ? "${state.dealer.name} ${state.dealer.sureName}"
                                                      .trim()
                                                : "Bayi Hesabı",
                                            style: GoogleFonts.inter(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: white,
                                              letterSpacing: 0.3,
                                              shadows: [
                                                Shadow(
                                                  color: blackSoft,
                                                  offset: const Offset(0, 1),
                                                  blurRadius: 1.5,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const Spacer(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.only(top: 24, left: 24, right: 24),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          "İşlemler",
                          style: GoogleFonts.interTight(
                            textStyle: Theme.of(context).textTheme.titleMedium,
                            fontWeight: FontWeight.w600,
                            color: textGrey,
                          ),
                        ),
                      ),
                      _buildSettingItem(
                        context: context,
                        icon: Icons.people_outline,
                        title: "Çiftçilerim",
                        iconBgColor: teal,
                        onTap: () {
                          context.navigateTo(
                            DealerFarmerPage(dealerId: state.dealer.id),
                          );
                        },
                      ),
                      const SizedBox(height: 32),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          "Ayarlar",
                          style: GoogleFonts.interTight(
                            textStyle: Theme.of(context).textTheme.titleMedium,
                            fontWeight: FontWeight.w600,
                            color: textGrey,
                          ),
                        ),
                      ),
                      _buildSettingItem(
                        context: context,
                        icon: Icons.logout_rounded,
                        title: "Çıkış Yap",
                        iconBgColor: red,
                        onTap: () async {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.remove('role');
                          await SupabaseDealerService().signOut();
                          if (context.mounted) {
                            context.navigateRemoveUntil(
                              const RoleSelectionPage(),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 32),
                    ]),
                  ),
                ),
              ],
            ),
          );
        }
        return const Scaffold(
          backgroundColor: surfaceColor,
          body: Center(child: CircularProgressIndicator(color: teal)),
        );
      },
    );
  }

  Widget _buildSettingItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color iconBgColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: blackLow,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconBgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: white, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.inter(
                  textStyle: Theme.of(context).textTheme.titleMedium,
                  fontWeight: FontWeight.w500,
                  color: iconBgColor == red ? red : black,
                ),
              ),
            ),
            if (iconBgColor != red)
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: textGrey,
              ),
          ],
        ),
      ),
    );
  }
}
