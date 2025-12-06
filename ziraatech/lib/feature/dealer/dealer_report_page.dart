import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/service/supabase_dealer_service.dart';

class DealerReportPage extends HookWidget {
  const DealerReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final dealerService = useMemoized(() => SupabaseDealerService());
    final dealerId = Supabase.instance.client.auth.currentUser?.id;
    final reportsFuture = useState<Future<List<Map<String, dynamic>>>?>(null);

    void refreshReports() {
      if (dealerId != null) {
        reportsFuture.value = dealerService.fetchReports(dealerId);
      }
    }

    useEffect(() {
      refreshReports();
      return null;
    }, []);

    Future<void> showAddReportDialog() async {
      // Fetch farmers first
      List<Map<String, dynamic>> farmers = [];
      if (dealerId != null) {
        farmers = await dealerService.fetchFarmers(dealerId);
      }

      if (!context.mounted) return;

      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (context) => _AddReportDialog(
          dealerId: dealerId!,
          dealerService: dealerService,
          farmers: farmers,
          onSuccess: refreshReports,
        ),
      );
    }

    if (dealerId == null) {
      return const Scaffold(body: Center(child: Text("Oturum hatası")));
    }

    return Scaffold(
      backgroundColor: surfaceColor,
      appBar: AppBar(
        title: Text(
          "Raporlar",
          style: GoogleFonts.interTight(
            textStyle: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: black),
          ),
        ),
        backgroundColor: white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: showAddReportDialog,
        backgroundColor: teal,
        icon: const Icon(Icons.add, color: white),
        label: Text(
          "Rapor Oluştur",
          style: GoogleFonts.inter(color: white, fontWeight: FontWeight.w600),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: reportsFuture.value,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: teal));
          } else if (snapshot.hasError) {
            return Center(child: Text("Hata: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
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
                          color: blackSoft,
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Icon(
                      CupertinoIcons.doc_chart,
                      size: 64,
                      color: tealMedium,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Henüz rapor oluşturmadınız",
                    style: GoogleFonts.interTight(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: black,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Çiftçileriniz için özel raporlar oluşturun.",
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      color: secondaryTextColor,
                    ),
                  ),
                ],
              ),
            );
          }

          final reports = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reports.length,
            itemBuilder: (context, index) {
              final report = reports[index];
              final farmer = report['farmer_id'];
              final date = DateTime.parse(report['date']).toLocal();

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: blackSoft,
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: tealLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(CupertinoIcons.doc_text, color: teal),
                  ),
                  title: Text(
                    report['title'] ?? 'Başlıksız',
                    style: GoogleFonts.interTight(
                      fontWeight: FontWeight.bold,
                      color: black,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        report['subtitle'] ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(color: secondaryTextColor),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.person_outline, size: 16, color: textGrey),
                          const SizedBox(width: 4),
                          Text(
                            "${farmer['name']} ${farmer['sure_name']}",
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: textGrey,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            "${date.day}.${date.month}.${date.year}",
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: textGrey,
                            ),
                          ),
                        ],
                      ),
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
}

// Hook Widget for Add Report Dialog
class _AddReportDialog extends HookWidget {
  final String dealerId;
  final SupabaseDealerService dealerService;
  final List<Map<String, dynamic>> farmers;
  final VoidCallback onSuccess;

  const _AddReportDialog({
    required this.dealerId,
    required this.dealerService,
    required this.farmers,
    required this.onSuccess,
  });

  @override
  Widget build(BuildContext context) {
    final titleController = useTextEditingController();
    final subtitleController = useTextEditingController();
    final titleFocusNode = useFocusNode();
    final subtitleFocusNode = useFocusNode();
    final selectedFarmerId = useState<String?>(null);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Yeni Rapor Oluştur",
                style: GoogleFonts.interTight(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: black,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: textGrey),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Farmer Dropdown
          DropdownButtonFormField<String>(
            initialValue: selectedFarmerId.value,
            decoration: InputDecoration(
              labelText: "Çiftçi Seçin",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: borderGrey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: teal),
              ),
            ),
            items: farmers.map((farmer) {
              return DropdownMenuItem<String>(
                value: farmer['id'],
                child: Text(
                  "${farmer['name']} ${farmer['sure_name']}",
                  style: GoogleFonts.inter(color: black),
                ),
              );
            }).toList(),
            onChanged: (value) {
              selectedFarmerId.value = value;
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: titleController,
            focusNode: titleFocusNode,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => subtitleFocusNode.requestFocus(),
            decoration: InputDecoration(
              labelText: "Rapor Başlığı",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: borderGrey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: teal),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: subtitleController,
            focusNode: subtitleFocusNode,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: "Rapor İçeriği",
              alignLabelWithHint: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: borderGrey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: teal),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () async {
                if (titleController.text.isEmpty ||
                    subtitleController.text.isEmpty ||
                    selectedFarmerId.value == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Lütfen tüm alanları doldurun"),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                final success = await dealerService.addReport(
                  dealerId,
                  selectedFarmerId.value!,
                  titleController.text.trim(),
                  subtitleController.text.trim(),
                  DateTime.now(),
                );

                if (context.mounted) {
                  if (success) {
                    Navigator.pop(context);
                    onSuccess();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Rapor başarıyla oluşturuldu"),
                        backgroundColor: teal,
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Rapor oluşturulurken hata oluştu"),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: teal,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                "Oluştur",
                style: GoogleFonts.interTight(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
