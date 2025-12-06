import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/service/supabase_farmer_service.dart';
import 'package:ziraatech/core/utils/project_context.dart';

class FarmerOrderPage extends StatefulWidget {
  const FarmerOrderPage({super.key, required this.farmerId});
  final String farmerId;

  @override
  State<FarmerOrderPage> createState() => _FarmerOrderPageState();
}

class _FarmerOrderPageState extends State<FarmerOrderPage> {
  Future<void> _updateStatus(int orderId) async {
    try {
      await SupabaseFarmerService().updateOrderStatus(orderId, 'teslim edildi');
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Sipariş teslim alındı olarak işaretlendi"),
            backgroundColor: teal,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Bir hata oluştu"),
            backgroundColor: red,
          ),
        );
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'bekliyor':
        return Colors.orange;
      case 'hazırlanıyor':
        return Colors.blue;
      case 'gönderildi':
        return Colors.purple;
      case 'teslim edildi':
        return teal;
      case 'iptal edildi':
        return red;
      default:
        return textGrey;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'bekliyor':
        return 'Bekliyor';
      case 'hazırlanıyor':
        return 'Hazırlanıyor';
      case 'gönderildi':
        return 'Yolda';
      case 'teslim edildi':
        return 'Teslim Edildi';
      case 'iptal edildi':
        return 'İptal Edildi';
      default:
        return status;
    }
  }

  Color _getStatusBackgroundColor(String status) {
    switch (status.toLowerCase()) {
      case 'bekliyor':
        return const Color(0xFFFFF3E0); // Orange 50
      case 'hazırlanıyor':
        return const Color(0xFFE3F2FD); // Blue 50
      case 'gönderildi':
        return const Color(0xFFF3E5F5); // Purple 50
      case 'teslim edildi':
        return const Color(0xFFE0F2F1); // Teal 50
      case 'iptal edildi':
        return const Color(0xFFFFEBEE); // Red 50
      default:
        return const Color(0xFFF5F5F5); // Grey 100
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          "Siparişlerim",
          style: GoogleFonts.interTight(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: black,
          ),
        ),
      ),
      body: FutureBuilder(
        future: SupabaseFarmerService().fetchOrder(widget.farmerId),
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
                    child: Icon(
                      Icons.receipt_long_rounded,
                      size: 64,
                      color: tealMedium,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Geçmiş Sipariş Bulunamadı",
                    style: GoogleFonts.interTight(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: black,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Henüz bir sipariş vermediniz.",
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      color: secondaryTextColor,
                    ),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (BuildContext context, int index) {
              final order = snapshot.data![index];
              final date = DateTime.parse(order["created_at"]);
              final formattedDate = "${date.day}.${date.month}.${date.year}";
              final status = order["status"] ?? "bekliyor";
              final statusColor = _getStatusColor(status);
              final statusBgColor = _getStatusBackgroundColor(status);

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
                child: Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: statusBgColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.inventory_2_rounded,
                        color: statusColor,
                      ),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            order["product_id"]["title"],
                            style: GoogleFonts.interTight(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: black,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusBgColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _getStatusText(status),
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        formattedDate,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: secondaryTextColor,
                        ),
                      ),
                    ),
                    children: [
                      const Divider(color: dividerColor),
                      const SizedBox(height: 12),
                      _buildDetailRow(
                        icon: Icons.shopping_bag_outlined,
                        label: "Adet",
                        value: "${order["quantity"]} Adet",
                      ),
                      const SizedBox(height: 12),
                      _buildDetailRow(
                        icon: Icons.storefront_rounded,
                        label: "Bayi",
                        value: order["dealer_id"]["dealer_name"],
                      ),
                      const SizedBox(height: 12),
                      _buildDetailRow(
                        icon: Icons.phone_rounded,
                        label: "İletişim",
                        value: order["dealer_id"]["phone"],
                      ),
                      if (status == 'gönderildi') ...[
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => _updateStatus(order['id']),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: teal,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              "Teslim Aldım",
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: textGrey),
        const SizedBox(width: 12),
        Text(
          "$label:",
          style: GoogleFonts.inter(fontSize: 14, color: secondaryTextColor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: black,
            ),
          ),
        ),
      ],
    );
  }
}
