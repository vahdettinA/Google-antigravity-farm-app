import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/utils/project_context.dart';
import 'package:ziraatech/feature/farmer/farmer_product_detail_page.dart';

class FarmerCampaignDetailPage extends StatefulWidget {
  final Map<String, dynamic> campaign;
  final String farmerId;

  const FarmerCampaignDetailPage({
    super.key,
    required this.campaign,
    required this.farmerId,
  });

  @override
  State<FarmerCampaignDetailPage> createState() =>
      _FarmerCampaignDetailPageState();
}

class _FarmerCampaignDetailPageState extends State<FarmerCampaignDetailPage> {
  ValueNotifier<UniqueKey> futureKey = ValueNotifier(UniqueKey());

  @override
  void dispose() {
    futureKey.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productIds = List<int>.from(widget.campaign['product_ids'] ?? []);

    return Scaffold(
      backgroundColor: surfaceColor,
      appBar: AppBar(
        title: Text(
          widget.campaign['title'] ?? "Kampanya Ürünleri",
          style: GoogleFonts.interTight(
            textStyle: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: black),
          ),
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: black),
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
              future: _fetchCampaignProducts(productIds),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: teal),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          size: 80,
                          color: textGrey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Kampanyada ürün bulunamadı",
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            color: secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final product = snapshot.data![index];
                    return _buildProductCard(context, product);
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Map<String, dynamic> product) {
    return GestureDetector(
      onTap: () {
        context.navigateTo(
          FarmerProductDetailPage(product: product, farmerId: widget.farmerId),
        );
      },
      child: Container(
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: AspectRatio(
                aspectRatio: 1,
                child: Image.network(
                  product['image_url'] ?? '',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: surfaceColor,
                      child: const Icon(
                        Icons.image_not_supported,
                        size: 50,
                        color: textGrey,
                      ),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: surfaceColor,
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: teal,
                          strokeWidth: 2,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Product Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      product['title'] ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.interTight(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _fetchCampaignProducts(
    List<int> productIds,
  ) async {
    if (productIds.isEmpty) return [];

    try {
      final products = await Supabase.instance.client
          .from('product')
          .select('* , dealer_id(* )')
          .inFilter('id', productIds);

      return products;
    } catch (e) {
      return [];
    }
  }
}
