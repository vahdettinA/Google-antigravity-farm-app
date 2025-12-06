import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ziraatech/core/color.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:ziraatech/core/service/supabase_farmer_service.dart';
import 'package:ziraatech/core/utils/project_context.dart';
import 'package:ziraatech/feature/farmer/bloc/farmer_bloc.dart';
import 'package:ziraatech/feature/farmer/farmer_basket_page.dart';
import 'package:ziraatech/feature/farmer/farmer_report_all_page.dart';
import 'package:ziraatech/feature/farmer/farmer_task_all_page.dart';

class FarmerHomePage extends StatefulWidget {
  const FarmerHomePage({super.key});

  @override
  State<FarmerHomePage> createState() => _FarmerHomePageState();
}

class _FarmerHomePageState extends State<FarmerHomePage> {
  final CarouselSliderController sliderController = CarouselSliderController();
  ValueNotifier<UniqueKey> taskKey = ValueNotifier(UniqueKey());
  ValueNotifier<UniqueKey> reportKey = ValueNotifier(UniqueKey());
  int _currentCarouselIndex = 0;

  @override
  void dispose() {
    taskKey.dispose();
    reportKey.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FarmerBloc, FarmerState>(
      builder: (context, state) {
        if (state is FarmerLoaded) {
          return Scaffold(
            appBar: AppBar(
              actions: [
                IconButton(
                  onPressed: () {
                    context.navigateTo(
                      FarmerBasketPage(farmerId: state.farmer.id),
                    );
                  },
                  icon: Icon(Icons.shopping_bag_outlined, size: 24),
                ),
              ],
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              automaticallyImplyLeading: false,
              backgroundColor: white,
              title: Text(
                "Hoşgeldin ${state.farmer.name.toUpperCase()}",
                style: GoogleFonts.interTight(
                  textStyle: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: black),
                ),
              ),
            ),
            body: Padding(
              padding: const EdgeInsets.all(32.0),
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: context.h),
                  child: Column(
                    spacing: 24,
                    children: [
                      // Modern Carousel with Indicators
                      Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              decoration: BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black,
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: CarouselSlider(
                                carouselController: sliderController,
                                items: [
                                  Image.asset(
                                    "assets/tarım.jpg",
                                    fit: BoxFit.cover,
                                    height: context.h * 0.3,
                                  ),
                                  Image.asset(
                                    "assets/tarım.jpg",
                                    fit: BoxFit.cover,
                                    height: context.h * 0.3,
                                  ),
                                  Image.asset(
                                    "assets/tarım.jpg",
                                    fit: BoxFit.cover,
                                    height: context.h * 0.3,
                                  ),
                                ],
                                options: CarouselOptions(
                                  height: context.h * 0.27,
                                  viewportFraction: 1,
                                  autoPlay: true,
                                  autoPlayInterval: const Duration(seconds: 4),
                                  autoPlayAnimationDuration: const Duration(
                                    milliseconds: 800,
                                  ),
                                  enlargeCenterPage: false,
                                  onPageChanged: (index, reason) {
                                    setState(() {
                                      _currentCarouselIndex = index;
                                    });
                                  },
                                ),
                              ),
                            ),
                          ),
                          // Modern Carousel Indicators
                          Positioned(
                            bottom: 16,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                3,
                                (index) => AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  height: 8,
                                  width: _currentCarouselIndex == index
                                      ? 24
                                      : 8,
                                  decoration: BoxDecoration(
                                    color: _currentCarouselIndex == index
                                        ? white
                                        : textGrey,
                                    borderRadius: BorderRadius.circular(4),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black,
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Görevler",
                            style: GoogleFonts.interTight(
                              textStyle: Theme.of(
                                context,
                              ).textTheme.titleMedium?.copyWith(color: black),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      FarmerTaskAllPage(id: state.farmer.id),
                                ),
                              ).then((value) {
                                taskKey.value = UniqueKey();
                              });
                            },
                            child: Text(
                              "Tümü",
                              style: GoogleFonts.interTight(
                                textStyle: Theme.of(
                                  context,
                                ).textTheme.titleMedium?.copyWith(color: teal),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: borderGrey),
                          color: white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        height: context.h * 0.3,
                        width: context.w,
                        child: ValueListenableBuilder(
                          valueListenable: taskKey,
                          builder: (context, value, child) {
                            return FutureBuilder(
                              key: taskKey.value,
                              future: SupabaseFarmerService().fecthTask(
                                state.farmer.id,
                                3,
                              ),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }
                                if (!snapshot.hasData ||
                                    snapshot.data!.isEmpty) {
                                  return Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      spacing: 16,
                                      children: [
                                        SizedBox(
                                          width: 100,
                                          height: 100,
                                          child: Image.asset(
                                            "assets/task.png",
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        Text(
                                          "Eklenen görev yok",
                                          style: GoogleFonts.interTight(
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .titleSmall
                                                ?.copyWith(color: textGrey),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                                return ListView.builder(
                                  shrinkWrap: true,
                                  physics: NeverScrollableScrollPhysics(),
                                  itemCount: snapshot.data!.length,
                                  itemBuilder: (context, index) {
                                    return ListTile(
                                      trailing: IconButton(
                                        onPressed: () async {
                                          await SupabaseFarmerService()
                                              .deleteTask(
                                                snapshot.data![index]["id"],
                                                state.farmer.id,
                                              );
                                          taskKey.value = UniqueKey();
                                        },
                                        icon: Icon(
                                          CupertinoIcons.trash,
                                          color: red,
                                        ),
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
                                    );
                                  },
                                );
                              },
                            );
                          },
                        ),
                      ),
                      //report
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Raporlar",
                            style: GoogleFonts.interTight(
                              textStyle: Theme.of(
                                context,
                              ).textTheme.titleMedium?.copyWith(color: black),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      FarmerReportAllPage(id: state.farmer.id),
                                ),
                              ).then((value) {
                                taskKey.value = UniqueKey();
                              });
                            },
                            child: Text(
                              "Tümü",
                              style: GoogleFonts.interTight(
                                textStyle: Theme.of(
                                  context,
                                ).textTheme.titleMedium?.copyWith(color: teal),
                              ),
                            ),
                          ),
                        ],
                      ),

                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: borderGrey),
                          color: white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        height: context.h * 0.3,
                        width: context.w,
                        child: ValueListenableBuilder(
                          valueListenable: reportKey,
                          builder: (context, value, child) {
                            return FutureBuilder(
                              key: reportKey.value,
                              future: SupabaseFarmerService().fecthReport(
                                state.farmer.id,
                                3,
                              ),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }
                                if (!snapshot.hasData ||
                                    snapshot.data!.isEmpty) {
                                  return Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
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
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .titleSmall
                                                ?.copyWith(color: textGrey),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                                return ListView.builder(
                                  shrinkWrap: true,
                                  physics: NeverScrollableScrollPhysics(),
                                  itemCount: snapshot.data!.length,
                                  itemBuilder: (context, index) {
                                    return ListTile(
                                      trailing: IconButton(
                                        onPressed: () async {
                                          await SupabaseFarmerService()
                                              .deleteReport(
                                                snapshot.data![index]["id"],
                                                state.farmer.id,
                                              );
                                          reportKey.value = UniqueKey();
                                        },
                                        icon: Icon(
                                          CupertinoIcons.trash,
                                          color: red,
                                        ),
                                      ),
                                      subtitle: Text(
                                        snapshot
                                            .data![index]["dealer_id"]["name"]
                                            .toString(),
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
                                    );
                                  },
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        return Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
