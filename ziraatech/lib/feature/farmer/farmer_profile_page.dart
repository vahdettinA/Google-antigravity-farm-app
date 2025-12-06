import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/service/supabase_farmer_service.dart';
import 'package:ziraatech/core/utils/project_context.dart';
import 'package:ziraatech/feature/common/role_selection_page.dart';
import 'package:ziraatech/feature/farmer/bloc/farmer_bloc.dart';
import 'package:ziraatech/feature/farmer/farmer_basket_page.dart';
import 'package:ziraatech/feature/farmer/farmer_order_page.dart';
import 'package:ziraatech/feature/farmer/farmer_profile_dealer_page.dart';

class FarmerProfilePage extends StatefulWidget {
  const FarmerProfilePage({super.key});

  @override
  State<FarmerProfilePage> createState() => _FarmerProfilePageState();
}

class _FarmerProfilePageState extends State<FarmerProfilePage> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FarmerBloc, FarmerState>(
      builder: (context, state) {
        if (state is FarmerLoaded) {
          return Scaffold(
            backgroundColor: surfaceColor,
            body: CustomScrollView(
              slivers: [
                // Teal Header with Wavy Bottom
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
                            // Profile Card - Centered in header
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
                                          'https://ui-avatars.com/api/?name=${state.farmer.name}+${state.farmer.sureName}&background=2A9C8E&color=fff&size=200',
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
                                            "${state.farmer.name} ${state.farmer.sureName}",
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
                                            "Çiftçi Hesabı",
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
                // Content Section
                SliverPadding(
                  padding: const EdgeInsets.only(top: 24, left: 24, right: 24),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // İşlemler Section Title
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
                      // Menu Items
                      _buildSettingItem(
                        context: context,
                        icon: Icons.storefront_outlined,
                        title: "Bayilerim",
                        iconBgColor: teal,
                        onTap: () {
                          context.navigateTo(
                            FarmerProfileDealerPage(farmerId: state.farmer.id),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildSettingItem(
                        context: context,
                        icon: Icons.shopping_basket_outlined,
                        title: "Sepetim",
                        iconBgColor: Colors.blue,
                        onTap: () {
                          context.navigateTo(
                            FarmerBasketPage(farmerId: state.farmer.id),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildSettingItem(
                        context: context,
                        icon: Icons.receipt_long_outlined,
                        title: "Siparişlerim",
                        iconBgColor: Colors.purple,
                        onTap: () {
                          context.navigateTo(
                            FarmerOrderPage(farmerId: state.farmer.id),
                          );
                        },
                      ),
                      const SizedBox(height: 32),
                      // Ayarlar Section Title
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
                      // Logout Button
                      _buildSettingItem(
                        context: context,
                        icon: Icons.logout_rounded,
                        title: "Çıkış Yap",
                        iconBgColor: red,
                        onTap: () async {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.remove('role');
                          await SupabaseFarmerService().signOut();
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
        return const SizedBox.shrink();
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
