import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ziraatech/core/color.dart';
import 'package:ziraatech/core/service/supabase_farmer_service.dart';
import 'package:ziraatech/core/utils/project_context.dart';

@immutable
class FarmerTaskAllPage extends HookWidget {
  const FarmerTaskAllPage({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final futureKey = useState(UniqueKey());
    final titleController = useTextEditingController();
    final subTitleController = useTextEditingController();
    final titleNode = useFocusNode();
    final subTitleNode = useFocusNode();
    final selectDate = useState<DateTime?>(null);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: teal,
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) {
              return StatefulBuilder(
                builder: (context, setStateBottomSheet) {
                  return Container(
                    height: MediaQuery.of(context).size.height * 0.92,
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 12,
                      bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    child: Column(
                      spacing: 20,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Drag handle
                        Center(
                          child: Container(
                            width: 40,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),

                        // Title
                        Column(
                          spacing: 8,
                          children: [
                            TextField(
                              focusNode: titleNode,
                              controller: titleController,
                              textInputAction: TextInputAction.next,
                              onSubmitted: (_) => FocusScope.of(
                                context,
                              ).requestFocus(subTitleNode),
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
                                hintText: "Başlık",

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

                            // Subtitle
                            TextField(
                              focusNode: subTitleNode,
                              controller: subTitleController,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) =>
                                  FocusScope.of(context).unfocus(),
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
                                hintText: "Açıklama",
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

                        // Date picker
                        InkWell(
                          onTap: () async {
                            DateTime? picked = await showDatePicker(
                              locale: const Locale('tr'),
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2025),
                              lastDate: DateTime(2100),
                            );

                            if (picked != null) {
                              // Update the hook state
                              selectDate.value = picked;
                              // Update the bottom sheet UI
                              setStateBottomSheet(() {});
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                              horizontal: 12,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(width: 1, color: borderGrey),
                              color: white,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  selectDate.value == null
                                      ? "Tarih Seç"
                                      : "${selectDate.value!.day}/${selectDate.value!.month}/${selectDate.value!.year}",
                                  style: GoogleFonts.inter(fontSize: 16),
                                ),
                                Icon(Icons.calendar_today, size: 20),
                              ],
                            ),
                          ),
                        ),

                        Spacer(),

                        // Save button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: teal,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () async {
                              if (id != "" &&
                                  titleController.text != "" &&
                                  subTitleController.text != "" &&
                                  selectDate.value != null) {
                                await SupabaseFarmerService().addTask(
                                  id,
                                  titleController.text,
                                  subTitleController.text,
                                  selectDate.value!,
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      "Lütfen bütün alanları doldurun",
                                    ),
                                  ),
                                );
                              }
                              titleController.clear();
                              subTitleController.clear();
                              selectDate.value = null; // Reset date
                              if (context.mounted) {
                                context.navigatePop();
                                futureKey.value = UniqueKey();
                              }
                            },
                            child: Text(
                              "Kaydet",
                              style: GoogleFonts.inter(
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
                },
              );
            },
          );
        },
        label: Text(
          "Görev Ekle",
          style: GoogleFonts.inter(
            textStyle: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(color: white),
          ),
        ),
        icon: Icon(Icons.add, color: white),
      ),
      appBar: AppBar(
        title: Text(
          "Görevler",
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
      body: FutureBuilder(
        key: futureKey.value,
        future: SupabaseFarmerService().fecthTask(id, null),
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
                    child: Image.asset("assets/task.png", fit: BoxFit.cover),
                  ),
                  Text(
                    "Eklenen görev yok",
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
                      padding: const EdgeInsets.all(15.0),
                      child: Column(
                        spacing: 8,
                        children: [
                          ListTile(
                            trailing: IconButton(
                              onPressed: () async {
                                await SupabaseFarmerService().deleteTask(
                                  snapshot.data![index]["id"],
                                  id,
                                );
                                futureKey.value = UniqueKey();
                              },
                              icon: Icon(CupertinoIcons.trash, color: red),
                            ),
                            subtitle: Text(
                              "${snapshot.data![index]["date"]}",
                              style: GoogleFonts.interTight(
                                textStyle: Theme.of(
                                  context,
                                ).textTheme.titleSmall?.copyWith(color: black),
                              ),
                            ),
                            title: Text(
                              snapshot.data![index]["title"],
                              style: GoogleFonts.interTight(
                                textStyle: Theme.of(
                                  context,
                                ).textTheme.titleSmall?.copyWith(color: black),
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
      ),
    );
  }
}
