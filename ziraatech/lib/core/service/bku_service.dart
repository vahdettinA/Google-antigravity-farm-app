import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:ziraatech/core/model/bku_model.dart';

@immutable
class BkuService {
  final Dio _dio = Dio();

  Future<List<Data>> fetchBku(String url) async {
    try {
      final res = await _dio.get(url);
      if (res.statusCode == HttpStatus.ok) {
        final model = BkuModel.fromJson(res.data);
        return model.data;
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}
