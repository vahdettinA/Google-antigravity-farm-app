import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/service/supabase_farmer_service.dart';
import 'package:ziraatech/core/utils/project_context.dart';
import 'package:ziraatech/feature/farmer/bloc/farmer_bloc.dart';
import 'package:ziraatech/feature/farmer/farmer_product_detail_page.dart';
import 'package:ziraatech/feature/farmer/farmer_profile_dealer_page.dart';

class FarmerProductPage extends StatefulWidget {
  const FarmerProductPage({super.key});

  @override
  State<FarmerProductPage> createState() => _FarmerProductPageState();
}

class _FarmerProductPageState extends State<FarmerProductPage> {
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
                "Ürünler",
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

                      return _buildProductsView(context, state.farmer.id);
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
            child: Image.asset(
              "assets/product.png",
              width: 100,
              height: 100,
              fit: BoxFit.contain,
            ),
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
              "Ürünleri görebilmek için önce bir bayi seçmeniz gerekiyor.",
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

  Widget _buildProductsView(BuildContext context, String farmerId) {
    return FutureBuilder(
      future: SupabaseFarmerService().fetchProduct(farmerId),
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
                  child: Image.asset(
                    "assets/product.png",
                    width: 100,
                    height: 100,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  "Henüz Ürün Eklenmemiş",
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
                    "Bayileriniz ürün eklediğinde burada görünecektir.",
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
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: snapshot.data!.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.68,
          ),
          itemBuilder: (context, index) {
            final product = snapshot.data![index];
            return InkWell(
              onTap: () {
                context.navigateTo(
                  FarmerProductDetailPage(product: product, farmerId: farmerId),
                );
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image Section
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                            child: Image.network(
                              product["image_url"],
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    color: surfaceColor,
                                    child: const Icon(
                                      Icons.image_not_supported_rounded,
                                      color: textGrey,
                                      size: 32,
                                    ),
                                  ),
                            ),
                          ),
                          // Gradient Overlay
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            height: 80,
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Color(0x99000000),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          // Dealer Badge
                          Positioned(
                            top: 12,
                            left: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xE6FFFFFF),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(color: blackLow, blurRadius: 8),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.storefront_rounded,
                                    size: 14,
                                    color: teal,
                                  ),
                                  const SizedBox(width: 4),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 80,
                                    ),
                                    child: Text(
                                      product["dealer_id"]["name"],
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: teal,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Content Section
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product["title"],
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.interTight(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: black,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: surfaceColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                "İncele",
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: teal,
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
            );
          },
        );
      },
    );
  }
}
