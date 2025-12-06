import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/service/supabase_farmer_service.dart';

@immutable
class FarmerReportAllPage extends StatefulWidget {
  const FarmerReportAllPage({super.key, required this.id});
  final String id;

  @override
  State<FarmerReportAllPage> createState() => _FarmerReportAllPageState();
}

class _FarmerReportAllPageState extends State<FarmerReportAllPage> {
  ValueNotifier<UniqueKey> futureKey = ValueNotifier(UniqueKey());
  @override
  void dispose() {
    futureKey.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
        automaticallyImplyLeading: true,
      ),
      body: ValueListenableBuilder(
        valueListenable: futureKey,
        builder: (context, value, child) {
          return FutureBuilder(
            key: futureKey.value,
            future: SupabaseFarmerService().fecthReport(widget.id, null),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 16,
                    children: [
                      SizedBox(
                        width: 100,
                        height: 100,
                        child: Image.asset(
                          "assets/report.png",
                          fit: BoxFit.cover,
                        ),
                      ),
                      Text(
                        "Eklenen rapor yok",
                        style: GoogleFonts.interTight(
                          textStyle: Theme.of(
                            context,
                          ).textTheme.titleSmall?.copyWith(color: textGrey),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: snapshot.data!.length,
                      itemBuilder: (BuildContext context, int index) {
                        return Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            spacing: 8,
                            children: [
                              ListTile(
                                trailing: IconButton(
                                  onPressed: () async {
                                    await SupabaseFarmerService().deleteReport(
                                      snapshot.data![index]["id"],
                                      widget.id,
                                    );
                                    futureKey.value = UniqueKey();
                                  },
                                  icon: Icon(CupertinoIcons.trash, color: red),
                                ),
                                subtitle: Text(
                                  "${snapshot.data![index]["date"]}",
                                  style: GoogleFonts.interTight(
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(color: black),
                                  ),
                                ),
                                title: Text(
                                  snapshot.data![index]["title"],
                                  style: GoogleFonts.interTight(
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(color: black),
                                  ),
                                ),
                              ),
                              Divider(),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
