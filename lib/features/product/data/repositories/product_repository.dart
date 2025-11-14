// File: lib/features/product/data/repositories/product_repository.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:product_dashboard/core/utils/secure_storage.dart';
import '../models/product_model.dart';

class ProductRepository {
  static const String _baseUrl = 'https://dummyjson.com';
  static const String _localKey = 'local_products';
  final int pageSize = 20;

  /// Load products from local storage
  Future<List<ProductModel>> loadProducts() async {
    try {
      final localJson = await SecureStorage.read(_localKey);
      if (localJson != null && localJson.isNotEmpty) {
        final List<dynamic> localList = jsonDecode(localJson) as List<dynamic>;
        return localList
            .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
            .toList(growable: true);
      }
    } catch (e) {
      debugPrint('Local load error: $e');
    }
    return <ProductModel>[];
  }

  /// Save products to local storage
  Future<void> saveLocally(List<ProductModel> products) async {
    try {
      final List<Map<String, dynamic>> jsonList =
          products.map((p) => p.toJson()).toList();
      await SecureStorage.write(_localKey, jsonEncode(jsonList));
    } catch (e) {
      debugPrint('Save locally error: $e');
    }
  }

  /// Fetch products from API
  Future<List<ProductModel>> fetchFromApi({
    int limit = 20,
    int skip = 0,
    String? search,
    String? category,
  }) async {
    try {
      String url;
      if (search != null && search.isNotEmpty) {
        url = '$_baseUrl/products/search?q=$search&limit=$limit&skip=$skip';
      } else if (category != null && category.isNotEmpty) {
        url = '$_baseUrl/products/category/$category?limit=$limit&skip=$skip';
      } else {
        url = '$_baseUrl/products?limit=$limit&skip=$skip';
      }

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        final List<dynamic> productsJson = json['products'] as List<dynamic>;
        return productsJson
            .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
            .toList(growable: true);
      } else {
        debugPrint('API error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('API error: $e');
    }
    return <ProductModel>[];
  }

  /// Fetch categories from API
  Future<List<String>> fetchCategories() async {
    try {
      final response =
          await http.get(Uri.parse('$_baseUrl/products/categories'));
      if (response.statusCode == 200) {
        final List<dynamic> categories = jsonDecode(response.body) as List<dynamic>;
        return categories.map((c) => c.toString()).toList(growable: false);
      }
    } catch (e) {
      debugPrint('Categories error: $e');
    }
    return <String>[];
  }
}
