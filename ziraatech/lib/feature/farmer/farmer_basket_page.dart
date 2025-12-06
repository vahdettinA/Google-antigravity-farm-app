import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/service/supabase_farmer_service.dart';
import 'package:ziraatech/core/utils/project_context.dart';
import 'package:ziraatech/feature/farmer/bloc/farmer_basket_bloc.dart';
import 'package:ziraatech/feature/farmer/bloc/farmer_basket_event.dart';
import 'package:ziraatech/feature/farmer/bloc/farmer_basket_state.dart';

class FarmerBasketPage extends StatelessWidget {
  final String farmerId;
  const FarmerBasketPage({super.key, required this.farmerId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BasketBloc(farmerId)..add(LoadBasket(farmerId)),
      child: Scaffold(
        backgroundColor: surfaceColor,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: surfaceColor,
          surfaceTintColor: Colors.transparent,
          centerTitle: true,
          leading: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: blackLow, blurRadius: 8)],
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: black),
              onPressed: () => context.navigatePop(),
            ),
          ),
          title: Text(
            "Sepetim",
            style: GoogleFonts.interTight(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: black,
            ),
          ),
        ),
        body: BlocBuilder<BasketBloc, BasketState>(
          builder: (context, state) {
            if (state.loading) {
              return const Center(
                child: CircularProgressIndicator(color: teal),
              );
            }
            if (state.items.isEmpty) {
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
                      child: Icon(
                        Icons.shopping_basket_outlined,
                        size: 64,
                        // ignore: deprecated_member_use
                        color: tealMedium,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      "Sepetiniz Boş",
                      style: GoogleFonts.interTight(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "İhtiyacınız olan ürünleri sepetinize ekleyin.",
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        color: secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.items.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final item = state.items[index];
                      return Container(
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
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              // Product Image
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                  width: 80,
                                  height: 80,
                                  child: Image.network(
                                    item["product_id"]["image_url"],
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (
                                          context,
                                          error,
                                          stackTrace,
                                        ) => Container(
                                          color: surfaceColor,
                                          child: const Icon(
                                            Icons.image_not_supported_rounded,
                                            color: textGrey,
                                          ),
                                        ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Product Details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item["product_id"]["title"],
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.interTight(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: black,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      (item["product_id"]["dealer_id"] is Map)
                                          ? item["product_id"]["dealer_id"]["name"]
                                          : "",
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: secondaryTextColor,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    // Quantity Controls
                                    Row(
                                      children: [
                                        _buildQuantityButton(
                                          icon: Icons.remove_rounded,
                                          onTap: () {
                                            if (item["quantity"] > 1) {
                                              context.read<BasketBloc>().add(
                                                DecrementQuantity(index),
                                              );
                                            } else {
                                              context.read<BasketBloc>().add(
                                                RemoveItem(index),
                                              );
                                            }
                                          },
                                        ),
                                        Container(
                                          constraints: const BoxConstraints(
                                            minWidth: 32,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          child: Text(
                                            item["quantity"].toString(),
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.inter(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: black,
                                            ),
                                          ),
                                        ),
                                        _buildQuantityButton(
                                          icon: Icons.add_rounded,
                                          onTap: () => context
                                              .read<BasketBloc>()
                                              .add(IncrementQuantity(index)),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              // Delete Button
                              IconButton(
                                onPressed: () {
                                  context.read<BasketBloc>().add(
                                    RemoveItem(index),
                                  );
                                },
                                icon: const Icon(
                                  CupertinoIcons.trash,
                                  color: red,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Bottom Action Bar
                Container(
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
                    child: SizedBox(
                      width: double.infinity,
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
                        onPressed: () async {
                          await SupabaseFarmerService().addOrder(farmerId);

                          if (context.mounted) {
                            context.read<BasketBloc>().add(
                              LoadBasket(farmerId),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                duration: Duration(seconds: 1),
                                content: Text("Siparişiniz bayiye gönderildi"),
                                behavior: SnackBarBehavior.floating,
                                margin: EdgeInsets.all(16),
                              ),
                            );
                          }
                        },
                        child: Text(
                          "Siparişi Tamamla",
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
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
    );
  }

  Widget _buildQuantityButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderGrey),
        ),
        child: Icon(icon, size: 16, color: black),
      ),
    );
  }
}
