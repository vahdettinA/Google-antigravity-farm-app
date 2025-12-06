class FarmerModel {
  String id;
  String name;
  String sureName;
  String phone;
  String location;
  List<String> products;
  List<String> dealerId;
  FarmerModel({
    required this.id,
    required this.name,
    required this.sureName,
    required this.location,
    required this.phone,
    required this.products,
    required this.dealerId,
  });
}
