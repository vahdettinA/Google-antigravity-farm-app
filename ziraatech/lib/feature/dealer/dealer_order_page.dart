import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/service/supabase_dealer_service.dart';

class DealerOrderPage extends StatefulWidget {
  const DealerOrderPage({super.key});

  @override
  State<DealerOrderPage> createState() => _DealerOrderPageState();
}

class _DealerOrderPageState extends State<DealerOrderPage> {
  final SupabaseDealerService _dealerService = SupabaseDealerService();
  final String? _dealerId = Supabase.instance.client.auth.currentUser?.id;

  @override
  Widget build(BuildContext context) {
    final dealerId = _dealerId;
    if (dealerId == null) {
      return const Scaffold(
        body: Center(child: Text("Kullanıcı oturumu bulunamadı.")),
      );
    }

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: surfaceColor,
        appBar: AppBar(
          title: Text(
            "Siparişler",
            style: GoogleFonts.interTight(
              textStyle: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: black),
            ),
          ),
          backgroundColor: white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Container(
              height: 48,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: blackSoft,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                labelColor: teal,
                unselectedLabelColor: textGrey,
                labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
                padding: const EdgeInsets.all(4),
                tabs: const [
                  Tab(text: "Bekliyor"),
                  Tab(text: "Hazırlanıyor"),
                  Tab(text: "Gönderildi"),
                  Tab(text: "Teslim Edildi"),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            _OrderList(
              dealerId: dealerId,
              status: "bekliyor",
              service: _dealerService,
              nextStatus: "hazırlanıyor",
              buttonText: "Hazırlanıyor Olarak İşaretle",
              statusColor: Colors.orange,
              statusBackgroundColor: statusOrangeLow,
            ),
            _OrderList(
              dealerId: dealerId,
              status: "hazırlanıyor",
              service: _dealerService,
              nextStatus: "gönderildi",
              buttonText: "Kargoya Verildi Olarak İşaretle",
              statusColor: Colors.blue,
              statusBackgroundColor: statusBlueLow,
            ),
            _OrderList(
              dealerId: dealerId,
              status: "gönderildi",
              service: _dealerService,
              nextStatus: null, // Farmer confirms receipt
              buttonText: "",
              statusColor: Colors.indigo,
              statusBackgroundColor: statusIndigoLow,
            ),
            _OrderList(
              dealerId: dealerId,
              status: "teslim edildi",
              service: _dealerService,
              nextStatus: null,
              buttonText: "",
              statusColor: Colors.green,
              statusBackgroundColor: statusGreenLow,
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderList extends StatefulWidget {
  final String dealerId;
  final String status;
  final SupabaseDealerService service;
  final String? nextStatus;
  final String buttonText;
  final Color statusColor;
  final Color statusBackgroundColor;

  const _OrderList({
    required this.dealerId,
    required this.status,
    required this.service,
    this.nextStatus,
    required this.buttonText,
    required this.statusColor,
    required this.statusBackgroundColor,
  });

  @override
  State<_OrderList> createState() => _OrderListState();
}

class _OrderListState extends State<_OrderList> {
  late Future<List<Map<String, dynamic>>> _ordersFuture;

  @override
  void initState() {
    super.initState();
    _refreshOrders();
  }

  void _refreshOrders() {
    setState(() {
      _ordersFuture = widget.service.fetchOrders(
        widget.dealerId,
        widget.status,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _ordersFuture,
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
                    CupertinoIcons.doc_text,
                    size: 64,
                    color: tealMedium,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  "Sipariş Bulunamadı",
                  style: GoogleFonts.interTight(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: black,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Bu kategoride henüz bir sipariş yok.",
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    color: secondaryTextColor,
                  ),
                ),
              ],
            ),
          );
        }

        final orders = snapshot.data!;

        return RefreshIndicator(
          onRefresh: () async => _refreshOrders(),
          color: teal,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final product = order['product_id'];
              final farmer = order['farmer_id'];
              final quantity = order['quantity'];
              final date = DateTime.parse(order['created_at']).toLocal();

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
                child: Column(
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                CupertinoIcons.calendar,
                                size: 16,
                                color: textGrey,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "${date.day}.${date.month}.${date.year}",
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: textGrey,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: widget.statusBackgroundColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              widget.status.toUpperCase(),
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: widget.statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: borderGrey),
                    // Body
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              product['image_url'] ?? '',
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    width: 80,
                                    height: 80,
                                    color: Colors.grey[100],
                                    child: const Icon(
                                      Icons.image_not_supported,
                                      color: textGrey,
                                    ),
                                  ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product['title'] ?? 'Ürün Adı Yok',
                                  style: GoogleFonts.interTight(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: black,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Adet: $quantity",
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: secondaryTextColor,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const CircleAvatar(
                                      radius: 10,
                                      backgroundColor: tealLow,
                                      child: Icon(
                                        Icons.person,
                                        size: 12,
                                        color: teal,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "${farmer['name']} ${farmer['sure_name']}",
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: black,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Footer (Action Button)
                    if (widget.nextStatus != null) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () async {
                              final success = await widget.service
                                  .updateOrderStatus(
                                    order['id'],
                                    widget.nextStatus!,
                                  );
                              if (success) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        "Sipariş durumu güncellendi: ${widget.nextStatus}",
                                      ),
                                      backgroundColor: teal,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  );
                                  _refreshOrders();
                                }
                              } else {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text(
                                        "Güncelleme başarısız oldu.",
                                      ),
                                      backgroundColor: Colors.red,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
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
                              widget.buttonText,
                              style: GoogleFonts.interTight(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
