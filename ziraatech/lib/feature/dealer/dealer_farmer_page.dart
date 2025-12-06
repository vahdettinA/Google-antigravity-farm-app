import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/service/supabase_dealer_service.dart';
import 'package:ziraatech/core/utils/project_context.dart';

class DealerFarmerPage extends StatefulWidget {
  const DealerFarmerPage({super.key, required this.dealerId});
  final String dealerId;

  @override
  State<DealerFarmerPage> createState() => _DealerFarmerPageState();
}

class _DealerFarmerPageState extends State<DealerFarmerPage> {
  final ValueNotifier<UniqueKey> _refreshKey = ValueNotifier(UniqueKey());

  @override
  void dispose() {
    _refreshKey.dispose();
    super.dispose();
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);

    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Telefon açılamadı',
              style: GoogleFonts.inter(color: white),
            ),
            backgroundColor: red,
          ),
        );
      }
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
          "Çiftçilerim",
          style: GoogleFonts.interTight(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: black,
          ),
        ),
      ),
      body: ValueListenableBuilder<UniqueKey>(
        valueListenable: _refreshKey,
        builder: (context, key, child) {
          return FutureBuilder(
            key: key,
            future: SupabaseDealerService().fetchFarmers(widget.dealerId),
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
                          Icons.agriculture_rounded,
                          size: 64,
                          color: tealMedium,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "Bağlı Çiftçi Bulunamadı",
                        style: GoogleFonts.interTight(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: black,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Henüz bir çiftçi ile eşleşmediniz.",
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
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 16),
                itemBuilder: (BuildContext context, int index) {
                  final farmerData = snapshot.data![index];
                  final String farmerName =
                      "${farmerData["name"] ?? ""} ${farmerData["sure_name"] ?? ""}"
                          .trim();
                  final String phone = farmerData["phone"] ?? "";
                  final String location =
                      farmerData["location"] ?? "Konum Belirtilmemiş";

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
                        childrenPadding: const EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          16,
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: tealLow,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.person_rounded, color: teal),
                        ),
                        title: Text(
                          farmerName.isNotEmpty ? farmerName : "İsimsiz",
                          style: GoogleFonts.interTight(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: black,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            location,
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
                            icon: Icons.phone_rounded,
                            label: "Telefon",
                            value: phone.isNotEmpty ? phone : "Belirtilmemiş",
                            isPhone: phone.isNotEmpty,
                            onTap: phone.isNotEmpty
                                ? () => _makePhoneCall(phone)
                                : null,
                          ),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            icon: Icons.location_on_rounded,
                            label: "Adres",
                            value: location,
                          ),
                        ],
                      ),
                    ),
                  );
                },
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
    bool isPhone = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        decoration: isPhone && onTap != null
            ? BoxDecoration(
                color: tealLow,
                borderRadius: BorderRadius.circular(8),
              )
            : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: isPhone ? teal : textGrey),
            const SizedBox(width: 12),
            Text(
              "$label:",
              style: GoogleFonts.inter(fontSize: 14, color: secondaryTextColor),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isPhone ? teal : black,
                        decoration: isPhone ? TextDecoration.underline : null,
                      ),
                    ),
                  ),
                  if (isPhone && onTap != null)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: teal,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.call_rounded,
                        size: 16,
                        color: white,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
