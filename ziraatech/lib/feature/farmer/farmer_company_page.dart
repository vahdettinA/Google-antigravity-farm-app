import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/service/supabase_farmer_service.dart';
import 'package:ziraatech/core/utils/project_context.dart';
import 'package:ziraatech/feature/farmer/bloc/farmer_bloc.dart';
import 'package:ziraatech/feature/farmer/farmer_campaign_detail_page.dart';
import 'package:ziraatech/feature/farmer/farmer_profile_dealer_page.dart';

class FarmerCompanyPage extends StatefulWidget {
  const FarmerCompanyPage({super.key});

  @override
  State<FarmerCompanyPage> createState() => _FarmerCompanyPageState();
}

class _FarmerCompanyPageState extends State<FarmerCompanyPage> {
  ValueNotifier<UniqueKey> futureKey = ValueNotifier(UniqueKey());

  @override
  void dispose() {
    futureKey.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FarmerBloc, FarmerState>(
      builder: (context, state) {
        if (state is FarmerLoaded) {
          return Scaffold(
            backgroundColor: surfaceColor,
            appBar: AppBar(
              title: Text(
                "Kampanyalar",
                style: GoogleFonts.interTight(
                  textStyle: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: black),
                ),
              ),
              centerTitle: false,
              automaticallyImplyLeading: false,
              elevation: 0,
              backgroundColor: surfaceColor,
              surfaceTintColor: Colors.transparent,
            ),
            body: ValueListenableBuilder(
              valueListenable: futureKey,
              builder: (context, value, child) {
                return RefreshIndicator(
                  color: teal,
                  onRefresh: () async {
                    futureKey.value = UniqueKey();
                    await Future.delayed(const Duration(milliseconds: 500));
                  },
                  child: FutureBuilder<List<Map<String, dynamic>>>(
                    future: SupabaseFarmerService().fetchProfileByDealer(
                      state.farmer.id,
                    ),
                    builder: (context, dealerSnapshot) {
                      if (dealerSnapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: teal),
                        );
                      }

                      final hasDealers =
                          dealerSnapshot.hasData &&
                          dealerSnapshot.data!.isNotEmpty;

                      if (!hasDealers) {
                        return _buildNoDealerView(context, state.farmer.id);
                      }

                      return _buildCompaniesView(context, state.farmer.id);
                    },
                  ),
                );
              },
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

  Widget _buildNoDealerView(BuildContext context, String farmerId) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: blackLow,
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(Icons.campaign_rounded, size: 100, color: teal),
          ),
          const SizedBox(height: 24),
          Text(
            "Henüz Bayi Seçmediniz",
            style: GoogleFonts.interTight(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: black,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              "Kampanyaları görebilmek için önce bir bayi seçmeniz gerekiyor.",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 15,
                color: secondaryTextColor,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 220,
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: teal,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () {
                context.navigateTo(FarmerProfileDealerPage(farmerId: farmerId));
              },
              icon: const Icon(Icons.storefront_rounded, color: white),
              label: Text(
                "Bayi Seç",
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
    );
  }

  Widget _buildCompaniesView(BuildContext context, String farmerId) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: SupabaseFarmerService().fetchCompany(farmerId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: teal));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: blackLow,
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.campaign_rounded,
                    size: 100,
                    color: teal,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  "Henüz Kampanya Eklenmemiş",
                  style: GoogleFonts.interTight(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: black,
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    "Bayileriniz kampanya eklediğinde burada görünecektir.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      color: secondaryTextColor,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final offer = snapshot.data![index];
            final dealerInfo = offer['dealer_id'] as Map<String, dynamic>?;
            final dealerName = dealerInfo?['dealer_name'] ?? 'Bilinmeyen Bayi';

            return GestureDetector(
              onTap: () {
                context.navigateTo(
                  FarmerCampaignDetailPage(campaign: offer, farmerId: farmerId),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: blackLow,
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: tealLow,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.campaign_rounded,
                              color: teal,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  offer['title'] ?? '',
                                  style: GoogleFonts.interTight(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: black,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  offer['subtitle'] ?? '',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: secondaryTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: textGrey,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(color: dividerColor),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildInfoChip(
                            icon: Icons.store_rounded,
                            label: dealerName,
                          ),
                          _buildInfoChip(
                            icon: Icons.calendar_today,
                            label: _formatDate(offer['end_date']),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: teal),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: black,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}.${date.month}.${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}
