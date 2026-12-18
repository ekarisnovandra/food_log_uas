import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/food_product.dart';
import '../models/food_product_detail.dart';

class FoodApiService {
  // Jalankan dengan --dart-define=FOODLOG_CONTACT=email-kamu@example.com
  // agar User-Agent memiliki informasi kontak aplikasi.
  static const String _contact = String.fromEnvironment(
    'FOODLOG_CONTACT',
    defaultValue: 'contact@example.com',
  );

  final http.Client _client;
  final bool _ownsClient;
  FoodApiService({http.Client? client})
      : _client = client ?? http.Client(),
        _ownsClient = client == null;

  void dispose() {
    if (_ownsClient) _client.close();
  }

  /// Pencarian kata kunci menggunakan endpoint legacy (v1).
  /// V2 tidak mendukung pencarian teks bebas. Saat indonesiaOnly aktif,
  /// parameter tag memastikan negara produk difilter dari sisi server.
  Future<List<FoodProduct>> searchFoods(
    String keyword, {
    bool indonesiaOnly = true,
  }) async {
    final query = keyword.trim();
    if (query.isEmpty) return [];

    final params = <String, String>{
      'search_terms': query,
      'search_simple': '1',
      'action': 'process',
      'json': '1',
      'page_size': '24',
      'lc': 'id',
      'fields': 'code,product_name,product_name_id,product_name_en,brands,'
          'nutriments,image_front_small_url,image_small_url,countries_tags',
    };
    if (indonesiaOnly) {
      params.addAll({
        'tagtype_0': 'countries',
        'tag_contains_0': 'contains',
        'tag_0': 'Indonesia',
      });
    }
    final uri = Uri.https('world.openfoodfacts.org', '/cgi/search.pl', params);

    try {
      final response = await _client.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Accept-Language': 'id,en;q=0.7',
          'User-Agent': 'FoodLog/3.0 ($_contact)',
        },
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 429 || response.statusCode == 503) {
        throw const FoodApiException(
          'Batas pencarian tercapai atau server sibuk. Coba lagi nanti.',
        );
      }
      if (response.statusCode != 200) {
        throw FoodApiException(
          'Server gagal merespons (HTTP ${response.statusCode}).',
        );
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map || decoded['products'] is! List) {
        throw const FormatException('Struktur data tidak sesuai.');
      }
      final products = <FoodProduct>[];
      for (final item in decoded['products'] as List) {
        if (item is Map) {
          final product = FoodProduct.fromJson(Map<String, dynamic>.from(item));
          // Produk tanpa nama tidak ditampilkan untuk menjaga kualitas hasil.
          if (product.name != 'Produk tanpa nama') products.add(product);
        }
      }
      return products;
    } on TimeoutException {
      throw const FoodApiException(
        'Koneksi terlalu lama. Periksa internet Anda.',
      );
    } on FormatException {
      throw const FoodApiException('Data dari server tidak dapat dibaca.');
    } on http.ClientException {
      throw const FoodApiException('Tidak dapat tersambung ke Open Food Facts.');
    }
  }

  /// Mengambil detail lengkap satu produk menggunakan Open Food Facts API v2.
  Future<FoodProductDetail> fetchProductDetail(
    String code, {
    FoodProduct? fallback,
  }) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty || trimmed.startsWith('manual-')) {
      throw const FoodApiException(
        'Makanan manual tidak memiliki detail dari Open Food Facts.',
      );
    }

    final encodedCode = Uri.encodeComponent(trimmed);
    final uri = Uri.https(
      'world.openfoodfacts.org',
      '/api/v2/product/$encodedCode.json',
      {
        'lc': 'id',
        'fields': 'code,product_name,product_name_id,product_name_en,brands,'
            'nutriments,image_front_url,image_front_small_url,image_small_url,'
            'quantity,serving_size,nutriscore_grade,nova_group,'
            'ingredients_text_id,ingredients_text,ingredients_text_en,'
            'allergens_tags,categories_tags',
      },
    );

    try {
      final response = await _client.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Accept-Language': 'id,en;q=0.7',
          'User-Agent': 'FoodLog/3.0 ($_contact)',
        },
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 404) {
        throw const FoodApiException(
          'Detail produk tidak ditemukan di Open Food Facts.',
        );
      }
      if (response.statusCode == 429 || response.statusCode == 503) {
        throw const FoodApiException(
          'Batas permintaan tercapai atau server sibuk. Coba lagi nanti.',
        );
      }
      if (response.statusCode != 200) {
        throw FoodApiException(
          'Server gagal merespons (HTTP ${response.statusCode}).',
        );
      }

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map) {
        throw const FormatException('Struktur data tidak sesuai.');
      }
      if (decoded['status'] == 0 || decoded['product'] is! Map) {
        throw const FoodApiException(
          'Detail produk belum tersedia di basis data.',
        );
      }

      return FoodProductDetail.fromJson(
        Map<String, dynamic>.from(decoded['product'] as Map),
        fallback: fallback,
      );
    } on TimeoutException {
      throw const FoodApiException(
        'Koneksi terlalu lama. Periksa internet Anda.',
      );
    } on FormatException {
      throw const FoodApiException('Data detail produk tidak dapat dibaca.');
    } on http.ClientException {
      throw const FoodApiException('Tidak dapat tersambung ke Open Food Facts.');
    }
  }
}

class FoodApiException implements Exception {
  final String message;
  const FoodApiException(this.message);
  @override
  String toString() => message;
}