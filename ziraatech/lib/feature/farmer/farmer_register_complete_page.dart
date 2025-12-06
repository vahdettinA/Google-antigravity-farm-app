import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/model/farmer_model.dart';
import 'package:ziraatech/core/service/supabase_farmer_service.dart';
import 'package:ziraatech/core/utils/project_context.dart';
import 'package:ziraatech/feature/farmer/farmer_login_page.dart';

@immutable
class FarmerRegisterCompletePage extends HookWidget {
  const FarmerRegisterCompletePage({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final pageController = usePageController();
    final nameNode = useFocusNode();
    final sureNameNode = useFocusNode();
    final phoneNode = useFocusNode();
    final cityNode = useFocusNode();
    final productNode = useFocusNode();
    final nameController = useTextEditingController();
    final sureNameController = useTextEditingController();
    final phoneController = useTextEditingController();
    final cityController = useTextEditingController();
    final productController = useTextEditingController();

    final dealerId = useState<List<String>>([]);
    final products = useState<List<String>>([]);
    final availableDealers = useState<List<Map<String, dynamic>>>([]);
    final isDealersLoaded = useState(false);

    useEffect(() {
      Future<void> loadDealers() async {
        final dealers = await SupabaseFarmerService().fetchDealers();
        availableDealers.value = dealers;
        isDealersLoaded.value = true;
      }

      loadDealers();
      return null;
    }, []);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            spacing: 24,
            children: [
              Expanded(
                flex: 10,
                child: PageView(
                  physics: NeverScrollableScrollPhysics(),
                  controller: pageController,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          spacing: 24,
                          children: [
                            Text(
                              "Merhaba! Sizi tanımak için birkaç bilgi rica ediyoruz.",
                              style: GoogleFonts.interTight(
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(color: secondaryTextColor),
                              ),
                            ),
                            TextField(
                              focusNode: nameNode,
                              controller: nameController,
                              textInputAction: TextInputAction.next,
                              onSubmitted: (value) {
                                FocusScope.of(
                                  context,
                                ).requestFocus(sureNameNode);
                              },
                              cursorColor: teal,
                              style: GoogleFonts.inter(
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      color: black,
                                      fontWeight: FontWeight.w400,
                                    ),
                              ),
                              keyboardType: TextInputType.name,
                              decoration: InputDecoration(
                                hintText: "Adınız",
                                fillColor: white,
                                filled: true,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    width: 1,
                                    color: borderGrey,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    width: 1,
                                    color: Color(0xffe0e0e0),
                                  ),
                                ),
                              ),
                            ),
                            TextField(
                              focusNode: sureNameNode,
                              controller: sureNameController,
                              textInputAction: TextInputAction.next,
                              onSubmitted: (value) {
                                FocusScope.of(context).requestFocus(phoneNode);
                              },
                              cursorColor: teal,
                              style: GoogleFonts.inter(
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      color: black,
                                      fontWeight: FontWeight.w400,
                                    ),
                              ),
                              keyboardType: TextInputType.text,
                              decoration: InputDecoration(
                                hintText: "Soyadınız",
                                fillColor: white,
                                filled: true,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    width: 1,
                                    color: borderGrey,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    width: 1,
                                    color: Color(0xffe0e0e0),
                                  ),
                                ),
                              ),
                            ),
                            TextField(
                              focusNode: phoneNode,
                              controller: phoneController,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (value) {
                                FocusScope.of(context).unfocus();
                              },
                              cursorColor: teal,
                              style: GoogleFonts.inter(
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      color: black,
                                      fontWeight: FontWeight.w400,
                                    ),
                              ),
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                hintText: "Telefon numaranız",
                                fillColor: white,
                                filled: true,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    width: 1,
                                    color: borderGrey,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    width: 1,
                                    color: Color(0xffe0e0e0),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 50,
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: teal,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: () {
                              pageController.nextPage(
                                duration: Duration(milliseconds: 400),
                                curve: Curves.ease,
                              );
                            },

                            child: Text(
                              "Devam Et",
                              style: GoogleFonts.interTight(
                                textStyle: Theme.of(
                                  context,
                                ).textTheme.titleMedium?.copyWith(color: white),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    //2.sekme
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          spacing: 24,
                          children: [
                            Text(
                              "Hangi bölgedesiniz ve hangi ürünleri üretiyorsunuz?",
                              style: GoogleFonts.interTight(
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(color: secondaryTextColor),
                              ),
                            ),
                            TextField(
                              focusNode: cityNode,
                              controller: cityController,
                              textInputAction: TextInputAction.next,
                              onSubmitted: (value) {
                                FocusScope.of(
                                  context,
                                ).requestFocus(productNode);
                              },
                              cursorColor: teal,
                              style: GoogleFonts.inter(
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      color: black,
                                      fontWeight: FontWeight.w400,
                                    ),
                              ),
                              keyboardType: TextInputType.text,
                              decoration: InputDecoration(
                                hintText: "Şehir",
                                fillColor: white,
                                filled: true,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    width: 1,
                                    color: borderGrey,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    width: 1,
                                    color: Color(0xffe0e0e0),
                                  ),
                                ),
                              ),
                            ),
                            TextField(
                              focusNode: productNode,
                              controller: productController,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (value) {
                                FocusScope.of(context).unfocus();
                              },
                              cursorColor: teal,
                              style: GoogleFonts.inter(
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      color: black,
                                      fontWeight: FontWeight.w400,
                                    ),
                              ),
                              keyboardType: TextInputType.text,
                              decoration: InputDecoration(
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    if (productController.text != "") {
                                      final currentProducts = List<String>.from(
                                        products.value,
                                      );
                                      currentProducts.add(
                                        productController.text.trim(),
                                      );
                                      products.value = currentProducts;
                                      productController.clear();

                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text("Ürün listeye eklendi"),
                                          duration: Duration(milliseconds: 200),
                                        ),
                                      );
                                    }
                                  },
                                  icon: Text("Ekle"),
                                ),

                                hintText: "Ürünler",
                                fillColor: white,
                                filled: true,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    width: 1,
                                    color: borderGrey,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    width: 1,
                                    color: Color(0xffe0e0e0),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              height: 50,
                              width: 150,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: teal,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                onPressed: () {
                                  pageController.previousPage(
                                    duration: Duration(milliseconds: 400),
                                    curve: Curves.ease,
                                  );
                                },

                                child: Text(
                                  "Geri",
                                  style: GoogleFonts.interTight(
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(color: white),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 50,
                              width: 150,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: teal,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                onPressed: () async {
                                  // Eğer bayi yoksa direkt kayıt işlemini tamamla
                                  if (availableDealers.value.isEmpty) {
                                    bool
                                    response = await SupabaseFarmerService()
                                        .completeFarmer(
                                          FarmerModel(
                                            id: id,
                                            name: nameController.text.trim(),
                                            sureName: sureNameController.text
                                                .trim(),
                                            location: cityController.text
                                                .trim(),
                                            phone: phoneController.text.trim(),
                                            products: products.value,
                                            dealerId: [],
                                          ),
                                        );
                                    if (context.mounted) {
                                      if (response) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              "Tebrikler! Çiftçi kaydınız başarıyla oluşturuldu.",
                                            ),
                                            duration: Duration(seconds: 1),
                                          ),
                                        );
                                        context.navigateTo(
                                          const FarmerLoginPage(),
                                        );
                                      }
                                    }
                                  } else {
                                    // Bayi varsa 3. sayfaya git
                                    pageController.nextPage(
                                      duration: Duration(milliseconds: 400),
                                      curve: Curves.ease,
                                    );
                                  }
                                },

                                child: Text(
                                  availableDealers.value.isEmpty
                                      ? "Tamamla"
                                      : "Devam Et",
                                  style: GoogleFonts.interTight(
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(color: white),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    //3.sekme
                    Column(
                      children: [
                        Flexible(
                          flex: 2,
                          child: Text(
                            "Hangi bayilerle çalışıyorsunuz?",
                            style: GoogleFonts.interTight(
                              textStyle: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(color: secondaryTextColor),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 10,
                          child: availableDealers.value.isEmpty
                              ? Center(
                                  child: Text(
                                    "Sistemde kayıtlı bayi bulunamadı",
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      color: secondaryTextColor,
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: availableDealers.value.length,
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                        String dealerIdStr =
                                            availableDealers.value[index]["id"];
                                        String name = availableDealers
                                            .value[index]["dealer_name"];
                                        return ListTile(
                                          title: Text(name),
                                          trailing: Checkbox(
                                            value: dealerId.value.contains(
                                              dealerIdStr,
                                            ),
                                            onChanged: (bool? value) {
                                              final currentDealerIds =
                                                  List<String>.from(
                                                    dealerId.value,
                                                  );
                                              if (value == true) {
                                                currentDealerIds.add(
                                                  dealerIdStr,
                                                );
                                              } else {
                                                currentDealerIds.remove(
                                                  dealerIdStr,
                                                );
                                              }
                                              dealerId.value = currentDealerIds;
                                            },
                                          ),
                                        );
                                      },
                                ),
                        ),
                        Flexible(
                          flex: 2,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                height: 50,
                                width: 150,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: teal,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  onPressed: () {
                                    pageController.previousPage(
                                      duration: Duration(milliseconds: 400),
                                      curve: Curves.ease,
                                    );
                                  },

                                  child: Text(
                                    "Geri",
                                    style: GoogleFonts.interTight(
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(color: white),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: 50,
                                width: 150,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: teal,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  onPressed: () async {
                                    bool
                                    response = await SupabaseFarmerService()
                                        .completeFarmer(
                                          FarmerModel(
                                            id: id,
                                            name: nameController.text.trim(),
                                            sureName: sureNameController.text
                                                .trim(),
                                            location: cityController.text
                                                .trim(),
                                            phone: phoneController.text.trim(),
                                            products: products.value,
                                            dealerId: dealerId.value,
                                          ),
                                        );
                                    if (context.mounted) {
                                      if (response) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              dealerId.value.isEmpty
                                                  ? "Tebrikler! Çiftçi kaydınız başarıyla oluşturuldu."
                                                  : "Tebrikler! Çiftçi kaydınız başarıyla oluşturuldu. Bayi bilgileri sisteme eklendi.",
                                            ),
                                            duration: Duration(seconds: 1),
                                          ),
                                        );
                                        context.navigateTo(
                                          const FarmerLoginPage(),
                                        );
                                      }
                                    }
                                  },

                                  child: Text(
                                    "Tamamla",
                                    style: GoogleFonts.interTight(
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(color: white),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Flexible(
                flex: 2,

                child: SmoothPageIndicator(
                  controller: pageController,
                  count: 3,
                  effect: ExpandingDotsEffect(
                    activeDotColor: teal,
                    dotColor: dotColor,
                    dotWidth: 16,
                    dotHeight: 6,
                    radius: 8,
                    expansionFactor: 2,
                    spacing: 8,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
