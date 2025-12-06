import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ziraatech/core/model/dealer_model.dart';

class SupabaseDealerService {
  Future<DealerModel?> getDealer() async {
    try {
      final dealerResponse = await Supabase.instance.client
          .from('dealer')
          .select()
          .eq('id', Supabase.instance.client.auth.currentUser!.id)
          .single();

      return DealerModel(
        id: dealerResponse['id'],
        name: dealerResponse['name'],
        sureName: dealerResponse['sure_name'] ?? '',
        dealerName: dealerResponse['dealer_name'] ?? '',
        phone: dealerResponse['phone'] ?? '',
        location: dealerResponse['location'] ?? '',
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> signOut() async {
    await Supabase.instance.client.auth.signOut();
  }

  /// Fetches orders for a specific dealer filtered by status.
  /// Returns a list of orders with product and farmer details.
  Future<List<Map<String, dynamic>>> fetchOrders(
    String dealerId,
    String status,
  ) async {
    try {
      final response = await Supabase.instance.client
          .from('order')
          .select('*, product_id(*), farmer_id(*)')
          .eq('dealer_id', dealerId)
          .eq('status', status)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  /// Updates the status of a specific order.
  Future<bool> updateOrderStatus(int orderId, String newStatus) async {
    try {
      await Supabase.instance.client
          .from('order')
          .update({'status': newStatus})
          .eq('id', orderId);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Fetches products for a specific dealer.
  Future<List<Map<String, dynamic>>> fetchProducts(String dealerId) async {
    try {
      final response = await Supabase.instance.client
          .from('product')
          .select()
          .eq('dealer_id', dealerId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  /// Adds a new product with an image.
  Future<bool> addProduct(
    String dealerId,
    String title,
    String description,
    Uint8List imageBytes,
    String imageName,
  ) async {
    try {
      final supabase = Supabase.instance.client;
      final String path =
          '$dealerId/${DateTime.now().millisecondsSinceEpoch}_$imageName';

      // Determine content type
      String contentType = 'application/octet-stream';
      if (imageName.toLowerCase().endsWith('.jpg') ||
          imageName.toLowerCase().endsWith('.jpeg')) {
        contentType = 'image/jpeg';
      } else if (imageName.toLowerCase().endsWith('.png')) {
        contentType = 'image/png';
      }

      // Upload image
      await supabase.storage
          .from('product_image')
          .uploadBinary(
            path,
            imageBytes,
            fileOptions: FileOptions(upsert: true, contentType: contentType),
          );

      // Get public URL
      final String imageUrl = supabase.storage
          .from('product_image')
          .getPublicUrl(path);

      // Insert product
      await supabase.from('product').insert({
        'dealer_id': dealerId,
        'title': title,
        'description': description,
        'image_url': imageUrl,
      });

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Deletes a product and its associated image.
  Future<bool> deleteProduct(int productId, String imageUrl) async {
    try {
      final supabase = Supabase.instance.client;

      // 1. Clean up campaigns (offer table) first (remove product_id from arrays)
      // Fetch campaigns that contain this product_id
      final List<dynamic> offers = await supabase
          .from('offer')
          .select('id, product_ids')
          .contains('product_ids', [productId]);

      for (var offer in offers) {
        List<dynamic> productIds = List.from(offer['product_ids']);
        productIds.remove(productId);

        await supabase
            .from('offer')
            .update({'product_ids': productIds})
            .eq('id', offer['id']);
      }

      // 2. Delete from order table (Foreign Key constraint requires this before product deletion)
      await supabase.from('order').delete().eq('product_id', productId);

      // 3. Delete from basket table (Foreign Key constraint requires this before product deletion)
      await supabase.from('basket').delete().eq('product_id', productId);

      // 4. Delete from database
      await supabase.from('product').delete().eq('id', productId);

      // 5. Delete image from storage
      try {
        final Uri uri = Uri.parse(imageUrl);
        final List<String> segments = uri.pathSegments;
        final int bucketIndex = segments.indexOf('product_image');
        if (bucketIndex != -1 && bucketIndex + 1 < segments.length) {
          final String path = segments.sublist(bucketIndex + 1).join('/');
          await supabase.storage.from('product_image').remove([path]);
        }
      } catch (e) {
        // Image deletion failure shouldn't stop the process
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Updates an existing product.
  Future<bool> updateProduct(
    int productId,
    String title,
    String description,
    Uint8List? imageBytes,
    String? imageName,
    String currentImageUrl,
  ) async {
    try {
      final supabase = Supabase.instance.client;
      String imageUrl = currentImageUrl;

      if (imageBytes != null && imageName != null) {
        // 1. Delete old image
        try {
          final Uri uri = Uri.parse(currentImageUrl);
          final List<String> segments = uri.pathSegments;
          final int bucketIndex = segments.indexOf('product_image');
          if (bucketIndex != -1 && bucketIndex + 1 < segments.length) {
            final String path = segments.sublist(bucketIndex + 1).join('/');
            await supabase.storage.from('product_image').remove([path]);
          }
        } catch (e) {
          // Ignore deletion error, proceed to upload new one
        }

        // 2. Upload new image
        final String dealerId = supabase.auth.currentUser!.id;
        final String path =
            '$dealerId/${DateTime.now().millisecondsSinceEpoch}_$imageName';

        // Determine content type
        String contentType = 'application/octet-stream';
        if (imageName.toLowerCase().endsWith('.jpg') ||
            imageName.toLowerCase().endsWith('.jpeg')) {
          contentType = 'image/jpeg';
        } else if (imageName.toLowerCase().endsWith('.png')) {
          contentType = 'image/png';
        }

        await supabase.storage
            .from('product_image')
            .uploadBinary(
              path,
              imageBytes,
              fileOptions: FileOptions(upsert: true, contentType: contentType),
            );

        // 3. Get new URL
        imageUrl = supabase.storage.from('product_image').getPublicUrl(path);
      }

      // 4. Update database
      await supabase
          .from('product')
          .update({
            'title': title,
            'description': description,
            'image_url': imageUrl,
          })
          .eq('id', productId);

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Fetches reports created by the dealer.
  Future<List<Map<String, dynamic>>> fetchReports(String dealerId) async {
    try {
      final response = await Supabase.instance.client
          .from('report')
          .select('*, farmer_id(*)')
          .eq('dealer_id', dealerId)
          .order('date', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  /// Adds a new report for a specific farmer.
  Future<bool> addReport(
    String dealerId,
    String farmerId,
    String title,
    String subtitle,
    DateTime date,
  ) async {
    try {
      await Supabase.instance.client.from('report').insert({
        'dealer_id': dealerId,
        'farmer_id': farmerId,
        'title': title,
        'subtitle': subtitle,
        'date': date.toIso8601String(),
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Fetches farmers connected to the dealer.
  Future<List<Map<String, dynamic>>> fetchFarmers(String dealerId) async {
    try {
      final response = await Supabase.instance.client
          .from('dealer_farmer_connection')
          .select('farmer_id(*)')
          .eq('dealer_id', dealerId);

      // Extract the farmer object from the connection
      return List<Map<String, dynamic>>.from(
        response.map((e) => e['farmer_id']),
      );
    } catch (e) {
      return [];
    }
  }

  /// Fetches campaigns for a specific dealer.
  Future<List<Map<String, dynamic>>> fetchCampaigns(String dealerId) async {
    try {
      final response = await Supabase.instance.client
          .from('offer')
          .select()
          .eq('dealer_id', dealerId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  /// Adds a new campaign.
  Future<bool> addCampaign(
    String dealerId,
    String title,
    String subtitle,
    List<int> productIds,
    DateTime endDate,
  ) async {
    try {
      await Supabase.instance.client.from('offer').insert({
        'dealer_id': dealerId,
        'title': title,
        'subtitle': subtitle,
        'product_ids': productIds,
        'end_date': endDate.toIso8601String().split('T')[0],
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Updates an existing campaign.
  Future<bool> updateCampaign(
    int campaignId,
    String title,
    String subtitle,
    List<int> productIds,
    DateTime endDate,
  ) async {
    try {
      await Supabase.instance.client
          .from('offer')
          .update({
            'title': title,
            'subtitle': subtitle,
            'product_ids': productIds,
            'end_date': endDate.toIso8601String().split('T')[0],
          })
          .eq('id', campaignId);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Deletes a campaign.
  Future<bool> deleteCampaign(int campaignId) async {
    try {
      await Supabase.instance.client
          .from('offer')
          .delete()
          .eq('id', campaignId);
      return true;
    } catch (e) {
      return false;
    }
  }
}
