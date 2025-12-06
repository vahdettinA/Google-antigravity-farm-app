import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ziraatech/core/model/farmer_model.dart';
import 'package:ziraatech/core/model/response_model.dart';

class SupabaseFarmerService {
  Future<ResponseModel<User>> signUp(String email, String password) async {
    try {
      final AuthResponse response = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user != null) {
        return ResponseModel(
          message: "Kayıt başarılı, lütfen e-postanızı doğrulayın",
          data: response.user,
        );
      }
      return ResponseModel(message: "Bilinmeyen bir hata oluştu.", data: null);
    } on AuthException catch (e) {
      if (e.message.contains('User already registered')) {
        return ResponseModel(
          message: "Kullanıcı zaten kayıtlı. Lütfen giriş yapın.",
          data: null,
        );
      }
      if (e.message.contains('user_already_exists')) {
        return ResponseModel(
          message: "Bu e-posta ile başka kullanıcı kaydı var",
          data: null,
        );
      }
      return ResponseModel(
        message: "Kayıt başarısız oldu: ${e.message}",
        data: null,
      );
    } catch (e) {
      return ResponseModel(message: "Kayıt başarısız oldu", data: null);
    }
  }

  Future<ResponseModel<User>> signIn(String email, String password) async {
    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        return ResponseModel(
          message: "Kullanıcı bulunamadı veya şifre yanlış",
          data: null,
        );
      }

      return ResponseModel(message: "Giriş başarılı", data: response.user);
    } on AuthException catch (e) {
      if (e.message.contains('invalid_credentials')) {
        return ResponseModel(message: "E-posta veya şifre yanlış", data: null);
      }
      if (e.message.contains('user_not_found')) {
        return ResponseModel(message: "Kullanıcı kayıtlı değil", data: null);
      }
      if (e.message.contains('invalid_email')) {
        return ResponseModel(message: "Geçersiz e-posta adresi", data: null);
      }
      if (e.message.contains('invalid_password')) {
        return ResponseModel(
          message: "Şifreniz en az 6 karakter olmalı",
          data: null,
        );
      }

      return ResponseModel(message: "Giriş başarısız oldu", data: null);
    } catch (e) {
      return ResponseModel(message: "Giriş başarısız oldu", data: null);
    }
  }

  Future<List<Map<String, dynamic>>> fetchDealers() async {
    try {
      final response = await Supabase.instance.client
          .from('dealer')
          .select('id, dealer_name');

      if (response.isNotEmpty) {
        return response;
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> completeFarmer(FarmerModel model) async {
    try {
      final supabase = Supabase.instance.client;
      await supabase.from('farmer').insert({
        'id': model.id,
        'name': model.name,
        'sure_name': model.sureName,
        'phone': model.phone,
        'location': model.location,
        'products': jsonEncode(model.products),
      });

      // Sadece dealerId listesi boş değilse bağlantı ekle
      if (model.dealerId.isNotEmpty) {
        final connections = model.dealerId.map((dealerId) {
          return {'dealer_id': dealerId, 'farmer_id': model.id};
        }).toList();
        await supabase.from("dealer_farmer_connection").insert(connections);
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<FarmerModel?> getFarmer(String id) async {
    try {
      final farmerResponse = await Supabase.instance.client
          .from('farmer')
          .select()
          .eq('id', id)
          .single();

      final dealerConnectionResponse = await Supabase.instance.client
          .from('dealer_farmer_connection')
          .select('dealer_id')
          .eq('farmer_id', id);

      final List<String> dealerIds = (dealerConnectionResponse as List)
          .map((item) => item['dealer_id'].toString())
          .toList();

      final productsData = jsonDecode(farmerResponse['products']);
      final List<String> products = List<String>.from(productsData);

      return FarmerModel(
        id: farmerResponse['id'],
        name: farmerResponse['name'],
        sureName: farmerResponse['sure_name'],
        phone: farmerResponse['phone'],
        location: farmerResponse['location'],
        products: products,
        dealerId: dealerIds,
      );
    } catch (e) {
      return null;
    }
  }

  /// Checks if user exists in farmer table
  Future<bool> isFarmer(String userId) async {
    try {
      final response = await Supabase.instance.client
          .from('farmer')
          .select('id')
          .eq('id', userId)
          .maybeSingle();
      return response != null;
    } catch (e) {
      return false;
    }
  }

  /// Checks if user exists in dealer table
  Future<bool> isDealer(String userId) async {
    try {
      final response = await Supabase.instance.client
          .from('dealer')
          .select('id')
          .eq('id', userId)
          .maybeSingle();
      return response != null;
    } catch (e) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> fecthTask(String id, int? count) async {
    try {
      final farmerTaskResponse = count != null
          ? await Supabase.instance.client
                .from('task')
                .select()
                .eq('farmer_id', id)
                .limit(count)
          : await Supabase.instance.client
                .from('task')
                .select()
                .eq('farmer_id', id);
      return farmerTaskResponse;
    } catch (e) {
      return [];
    }
  }

  Future<void> addTask(
    String farmerId,
    String title,
    String subTitle,
    DateTime date,
  ) async {
    await Supabase.instance.client.from("task").insert({
      "title": title,
      "subtitle": subTitle,
      "date": date.toIso8601String(),
      "farmer_id": farmerId,
    });
  }

  Future<void> deleteTask(int id, String farmerId) async {
    await Supabase.instance.client
        .from('task')
        .delete()
        .eq('farmer_id', farmerId)
        .eq('id', id);
  }

  Future<void> deleteReport(int id, String farmerId) async {
    await Supabase.instance.client
        .from('report')
        .delete()
        .eq('farmer_id', farmerId)
        .eq('id', id);
  }

  Future<List<Map<String, dynamic>>> fecthReport(String id, int? count) async {
    try {
      final farmerReportResponse = count != null
          ? await Supabase.instance.client
                .from('report')
                .select('* , dealer_id(* )')
                .eq('farmer_id', id)
                .limit(count)
          : await Supabase.instance.client
                .from('report')
                .select('* , dealer_id(* )')
                .eq('farmer_id', id);
      return farmerReportResponse;
    } catch (e) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchProfileByDealer(String id) async {
    try {
      final farmerReportResponse = await Supabase.instance.client
          .from('dealer_farmer_connection')
          .select('* , dealer_id(* )')
          .eq('farmer_id', id);

      return farmerReportResponse;
    } catch (e) {
      return [];
    }
  }

  Future<void> addDealerConnection(String farmerId, String dealerId) async {
    try {
      await Supabase.instance.client.from('dealer_farmer_connection').insert({
        'farmer_id': farmerId,
        'dealer_id': dealerId,
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> fetchProduct(String id) async {
    final supabase = Supabase.instance.client;
    final dealerRows = await supabase
        .from('dealer_farmer_connection')
        .select('dealer_id')
        .eq("farmer_id", id);

    final dealerIds = dealerRows.map((e) => e['dealer_id']).toList();

    if (dealerIds.isEmpty) {
      return [];
    }

    final products = await supabase
        .from("product")
        .select('* , dealer_id(* )')
        .inFilter("dealer_id", dealerIds);

    return products;
  }

  Future<List<Map<String, dynamic>>> fetchCompany(String farmerId) async {
    final supabase = Supabase.instance.client;
    final dealerRows = await supabase
        .from('dealer_farmer_connection')
        .select('dealer_id')
        .eq("farmer_id", farmerId);

    final dealerIds = dealerRows.map((e) => e['dealer_id']).toList();

    if (dealerIds.isEmpty) {
      return [];
    }

    final offers = await supabase
        .from("offer")
        .select('* , dealer_id(* )')
        .inFilter("dealer_id", dealerIds);

    return offers;
  }

  /// Checks if a product is in any active campaign
  Future<bool> isProductInCampaign(int productId, String farmerId) async {
    try {
      final offers = await fetchCompany(farmerId);

      for (final offer in offers) {
        final productIds = List<int>.from(offer['product_ids'] ?? []);
        if (productIds.contains(productId)) {
          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> addBasket(
    String farmerId,
    String dealerId,
    int productId,
    int quantity,
  ) async {
    await Supabase.instance.client.from("basket").insert({
      "farmer_id": farmerId,
      "dealer_id": dealerId,
      "product_id": productId,
      "quantity": quantity,
    });
  }

  Future<bool> isProductBasket(int id) async {
    final item = await Supabase.instance.client
        .from("basket")
        .select()
        .eq("product_id", id)
        .maybeSingle();
    if (item != null) {
      return true;
    }
    return false;
  }

  Future<void> updateBasket(
    int quantity,
    String farmerId,
    int productId,
  ) async {
    await Supabase.instance.client
        .from("basket")
        .update({"quantity": quantity})
        .eq("farmer_id", farmerId)
        .eq("product_id", productId);
  }

  Future<void> deleteBasket(String farmerId, int productId) async {
    await Supabase.instance.client
        .from("basket")
        .delete()
        .eq("farmer_id", farmerId)
        .eq("product_id", productId);
  }

  Future<List<Map<String, dynamic>>> fetchBasket(String farmerId) async {
    final baskets = await Supabase.instance.client
        .from("basket")
        .select('* , product_id(*, dealer_id(*))')
        .eq("farmer_id", farmerId);
    if (baskets.isEmpty) {
      return [];
    }
    return baskets;
  }

  Future<void> addOrder(String farmerId) async {
    final baskets = await Supabase.instance.client
        .from("basket")
        .select()
        .eq("farmer_id", farmerId);

    final orders = baskets
        .map(
          (item) => {
            "farmer_id": item["farmer_id"],
            "dealer_id": item["dealer_id"],
            "product_id": item["product_id"],
            "quantity": item["quantity"],
            "status": "bekliyor",
          },
        )
        .toList();
    await Supabase.instance.client.from("order").insert(orders);
    await Supabase.instance.client
        .from("basket")
        .delete()
        .eq("farmer_id", farmerId);
  }

  Future<List<Map<String, dynamic>>> fetchOrder(String farmerId) async {
    final response = await Supabase.instance.client
        .from('order')
        .select('*, product_id(*), dealer_id(*)')
        .eq('farmer_id', farmerId)
        .order('created_at', ascending: false);
    return response;
  }

  Future<void> updateOrderStatus(int orderId, String status) async {
    await Supabase.instance.client
        .from('order')
        .update({'status': status})
        .eq('id', orderId);
  }

  Future<void> signOut() async {
    await Supabase.instance.client.auth.signOut();
  }
}
