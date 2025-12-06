import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/service/supabase_farmer_service.dart';
import 'package:ziraatech/core/utils/project_context.dart';

class FarmerProfileDealerPage extends HookWidget {
  const FarmerProfileDealerPage({super.key, required this.farmerId});
  final String farmerId;

  @override
  Widget build(BuildContext context) {
    final refreshKey = useState(UniqueKey());

    void refreshDealers() {
      refreshKey.value = UniqueKey();
    }

    Future<void> makePhoneCall(String phoneNumber) async {
      final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);

      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        if (context.mounted) {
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

    Future<void> addDealerConnection(String dealerId) async {
      try {
        await SupabaseFarmerService().addDealerConnection(farmerId, dealerId);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "Bayi başarıyla eklendi!",
                style: GoogleFonts.inter(color: white),
              ),
              backgroundColor: teal,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
          refreshDealers();
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "Bayi eklenirken bir hata oluştu.",
                style: GoogleFonts.inter(color: white),
              ),
              backgroundColor: red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      }
    }

    Widget buildDetailRow({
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
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: secondaryTextColor,
                ),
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

    void showAddDealerDialog(BuildContext context) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (BuildContext sheetContext) {
          // Önce mevcut bayileri al
          return FutureBuilder<List<Map<String, dynamic>>>(
            future: SupabaseFarmerService().fetchProfileByDealer(farmerId),
            builder: (context, currentDealersSnapshot) {
              if (currentDealersSnapshot.connectionState ==
                  ConnectionState.waiting) {
                return Container(
                  height: MediaQuery.of(context).size.height * 0.9,
                  decoration: const BoxDecoration(
                    color: white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: const Center(
                    child: CircularProgressIndicator(color: teal),
                  ),
                );
              }

              // Mevcut bayi ID'lerini al
              final currentDealerIds = (currentDealersSnapshot.data ?? [])
                  .map((dealer) => dealer['dealer_id']['id'] as String)
                  .toSet();

              // Tüm bayileri getir
              return FutureBuilder<List<Map<String, dynamic>>>(
                future: SupabaseFarmerService().fetchDealers(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Container(
                      height: MediaQuery.of(context).size.height * 0.9,
                      decoration: const BoxDecoration(
                        color: white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(color: teal),
                      ),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Container(
                      height: MediaQuery.of(context).size.height * 0.5,
                      padding: const EdgeInsets.all(24),
                      decoration: const BoxDecoration(
                        color: white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 40,
                            height: 4,
                            margin: const EdgeInsets.only(bottom: 24),
                            decoration: BoxDecoration(
                              color: borderGrey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(32),
                            decoration: BoxDecoration(
                              color: surfaceColor,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.storefront_rounded,
                              size: 64,
                              color: teal,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            "Bayi Bulunamadı",
                            style: GoogleFonts.interTight(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: black,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "Sistemde kayıtlı bayi bulunmamaktadır.",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              color: secondaryTextColor,
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: () => Navigator.pop(sheetContext),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: teal,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                "Tamam",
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

                  // Kullanılabilir bayi sayısını hesapla
                  final availableDealersCount = snapshot.data!
                      .where(
                        (dealer) => !currentDealerIds.contains(dealer["id"]),
                      )
                      .length;

                  return Container(
                    height: MediaQuery.of(context).size.height * 0.9,
                    decoration: const BoxDecoration(
                      color: white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Container(
                                width: 40,
                                height: 4,
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: borderGrey,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: tealLow,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.storefront_rounded,
                                      color: teal,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Bayi Seçin",
                                          style: GoogleFonts.interTight(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: black,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "$availableDealersCount bayi eklenebilir",
                                          style: GoogleFonts.inter(
                                            fontSize: 13,
                                            color: secondaryTextColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        Navigator.pop(sheetContext),
                                    icon: const Icon(Icons.close_rounded),
                                    color: secondaryTextColor,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 1, color: dividerColor),
                        Expanded(
                          child: ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: snapshot.data!.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final dealer = snapshot.data![index];
                              final isAlreadyAdded = currentDealerIds.contains(
                                dealer["id"],
                              );

                              return Opacity(
                                opacity: isAlreadyAdded ? 0.5 : 1.0,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: borderGrey,
                                      width: 1,
                                    ),
                                    boxShadow: isAlreadyAdded
                                        ? []
                                        : [
                                            BoxShadow(
                                              color: blackLow,
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                  ),
                                  child: ListTile(
                                    enabled: !isAlreadyAdded,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    leading: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: isAlreadyAdded
                                            ? surfaceColor
                                            : tealLow,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        isAlreadyAdded
                                            ? Icons.check_circle_rounded
                                            : Icons.storefront_rounded,
                                        color: isAlreadyAdded
                                            ? secondaryTextColor
                                            : teal,
                                        size: 24,
                                      ),
                                    ),
                                    title: Text(
                                      dealer["dealer_name"],
                                      style: GoogleFonts.interTight(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: isAlreadyAdded
                                            ? secondaryTextColor
                                            : black,
                                      ),
                                    ),
                                    subtitle: Text(
                                      isAlreadyAdded
                                          ? "Zaten Ekli"
                                          : "Bayiye bağlan",
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        color: secondaryTextColor,
                                      ),
                                    ),
                                    trailing: isAlreadyAdded
                                        ? null
                                        : Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: tealLow,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.arrow_forward_rounded,
                                              color: teal,
                                              size: 20,
                                            ),
                                          ),
                                    onTap: isAlreadyAdded
                                        ? null
                                        : () async {
                                            Navigator.pop(sheetContext);
                                            await addDealerConnection(
                                              dealer["id"],
                                            );
                                          },
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      );
    }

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
          "Bayilerim",
          style: GoogleFonts.interTight(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: black,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddDealerDialog(context),
        backgroundColor: teal,
        icon: const Icon(Icons.add_rounded, color: white),
        label: Text(
          "Yeni Bayi Ekle",
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: white,
          ),
        ),
      ),
      body: ValueListenableBuilder<UniqueKey>(
        valueListenable: refreshKey,
        builder: (context, key, child) {
          return FutureBuilder(
            key: key,
            future: SupabaseFarmerService().fetchProfileByDealer(farmerId),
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
                          Icons.storefront_rounded,
                          size: 64,
                          color: tealMedium,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "Bağlı Bayi Bulunamadı",
                        style: GoogleFonts.interTight(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: black,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Henüz bir bayi ile eşleşmediniz.",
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
                  final dealerData = snapshot.data![index]["dealer_id"];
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
                          child: const Icon(
                            Icons.store_mall_directory_rounded,
                            color: teal,
                          ),
                        ),
                        title: Text(
                          dealerData["dealer_name"],
                          style: GoogleFonts.interTight(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: black,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            dealerData["location"] ?? "Konum Belirtilmemiş",
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: secondaryTextColor,
                            ),
                          ),
                        ),
                        children: [
                          const Divider(color: dividerColor),
                          const SizedBox(height: 12),
                          buildDetailRow(
                            icon: Icons.person_rounded,
                            label: "Yetkili",
                            value:
                                "${dealerData["name"]} ${dealerData["sure_name"]}",
                          ),
                          const SizedBox(height: 12),
                          buildDetailRow(
                            icon: Icons.phone_rounded,
                            label: "Telefon",
                            value: dealerData["phone"],
                            isPhone: true,
                            onTap: () => makePhoneCall(dealerData["phone"]),
                          ),
                          const SizedBox(height: 12),
                          buildDetailRow(
                            icon: Icons.location_on_rounded,
                            label: "Adres",
                            value: dealerData["location"],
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
}
