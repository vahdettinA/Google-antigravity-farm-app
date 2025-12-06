import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/service/supabase_farmer_service.dart';
import 'package:ziraatech/core/utils/project_context.dart';
import 'package:ziraatech/feature/farmer/farmer_basket_page.dart';

class FarmerProductDetailPage extends StatefulWidget {
  const FarmerProductDetailPage({
    super.key,
    required this.farmerId,
    required this.product,
  });
  final Map<String, dynamic> product;
  final String farmerId;

  @override
  State<FarmerProductDetailPage> createState() =>
      _FarmerProductDetailPageState();
}

class _FarmerProductDetailPageState extends State<FarmerProductDetailPage> {
  ValueNotifier<int> quantity = ValueNotifier(1);
  bool isAddBasket = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: white,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: context.h * 0.45,
                pinned: true,
                backgroundColor: white,
                elevation: 0,
                surfaceTintColor: Colors.transparent,
                leading: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      // ignore: deprecated_member_use
                      BoxShadow(color: blackSoft, blurRadius: 8),
                    ],
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: black),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        widget.product["image_url"],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: surfaceColor,
                          child: const Icon(
                            Icons.image_not_supported_rounded,
                            size: 50,
                            color: textGrey,
                          ),
                        ),
                      ),
                      // Gradient overlay for better visibility if needed,
                      // but with white circle button it's fine.
                      // Adding a subtle bottom gradient for transition
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: 80,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                // ignore: deprecated_member_use
                                blackSemiMedium,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Dealer Info Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: tealLow,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.storefront_rounded,
                              size: 16,
                              color: teal,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              widget.product["dealer_id"]["name"],
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: teal,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Campaign Badge
                      FutureBuilder<bool>(
                        future: SupabaseFarmerService().isProductInCampaign(
                          widget.product['id'],
                          widget.farmerId,
                        ),
                        builder: (context, snapshot) {
                          if (snapshot.data == true) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: teal,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.local_offer,
                                      size: 16,
                                      color: white,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      "Kampanyalı Ürün",
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        widget.product["title"],
                        style: GoogleFonts.interTight(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: black,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "Ürün Açıklaması",
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: black,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.product["description"],
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          height: 1.6,
                          color: secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // Bottom Action Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: white,
                boxShadow: [
                  BoxShadow(
                    color: blackLow,
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: FutureBuilder(
                  future: SupabaseFarmerService().isProductBasket(
                    widget.product["id"],
                  ),
                  builder: (context, asyncSnapshot) {
                    if (asyncSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const SizedBox(
                        height: 56,
                        child: Center(
                          child: CircularProgressIndicator(color: teal),
                        ),
                      );
                    }

                    // Initialize isAddBasket from snapshot if data exists
                    if (asyncSnapshot.hasData && asyncSnapshot.data != null) {
                      // We don't want to overwrite local state if user already interacted,
                      // but for simplicity in this structure we can rely on the snapshot
                      // or better, use the local state initialized by snapshot if we were using initState.
                      // Since we are in build, we should be careful.
                      // Ideally this check should be in initState, but to keep logic structure similar to before:
                      isAddBasket = asyncSnapshot.data!;
                    }

                    return Row(
                      children: [
                        if (!isAddBasket) ...[
                          Container(
                            height: 56,
                            decoration: BoxDecoration(
                              color: surfaceColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: borderGrey),
                            ),
                            child: ValueListenableBuilder(
                              valueListenable: quantity,
                              builder: (context, value, child) {
                                return Row(
                                  children: [
                                    IconButton(
                                      onPressed: () {
                                        if (quantity.value > 1) {
                                          quantity.value -= 1;
                                        } else {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                "Adet 1 den az olamaz",
                                              ),
                                              duration: Duration(seconds: 1),
                                            ),
                                          );
                                        }
                                      },
                                      icon: const Icon(
                                        Icons.remove_rounded,
                                        color: black,
                                      ),
                                    ),
                                    SizedBox(
                                      width: 30,
                                      child: Text(
                                        "$value",
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.inter(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: black,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () {
                                        quantity.value += 1;
                                      },
                                      icon: const Icon(
                                        Icons.add_rounded,
                                        color: black,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                        ],
                        Expanded(
                          child: SizedBox(
                            height: 56,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: teal,
                                foregroundColor: white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: isAddBasket
                                  ? () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              FarmerBasketPage(
                                                farmerId: widget.farmerId,
                                              ),
                                        ),
                                      ).then((value) {
                                        setState(() {});
                                      });
                                    }
                                  : () async {
                                      await SupabaseFarmerService().addBasket(
                                        widget.farmerId,
                                        widget.product["dealer_id"]["id"],
                                        widget.product["id"],
                                        quantity.value,
                                      );
                                      setState(() {
                                        isAddBasket = true;
                                      });
                                    },
                              child: Text(
                                isAddBasket ? "Sepete Git" : "Sepete Ekle",
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
