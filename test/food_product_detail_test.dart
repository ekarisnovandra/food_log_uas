import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:foodlog/models/food_product.dart';
import 'package:foodlog/services/food_api_service.dart';

void main() {
  const fallback = FoodProduct(
    code: '8991234567890',
    name: 'Susu Uji',
    brand: 'Merek Uji',
    caloriesPer100g: 65,
    proteinPer100g: 3.5,
    imageUrl: null,
  );

  test('fetchProductDetail memetakan nutrisi v2, Nutri-Score, dan alergen', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/v2/product/8991234567890.json');
      final body = jsonEncode({
        'status': 1,
        'product': {
          'code': '8991234567890',
          'product_name_id': 'Susu Full Cream',
          'nutriscore_grade': 'b',
          'nova_group': 1,
          'allergens_tags': ['en:milk', 'id:milk'],
          'nutriments': {
            'energy-kcal_100g': 65,
            'proteins_100g': 3.5,
            'carbohydrates_100g': 4.8,
            'fat_100g': 3.6,
            'sodium_100g': 0.04,
          },
        },
      });
      return http.Response.bytes(utf8.encode(body), 200);
    });

    final api = FoodApiService(client: client);
    final detail = await api.fetchProductDetail(fallback.code, fallback: fallback);

    expect(detail.product.name, 'Susu Full Cream');
    expect(detail.product.brand, 'Merek Uji'); // terpakai dari fallback
    expect(detail.nutriScoreGrade, 'b');
    expect(detail.novaGroup, 1);
    expect(detail.carbsPer100g, 4.8);
    expect(detail.sodiumPer100g, 0.04);
    expect(detail.allergens, ['Milk']); // ter-deduplikasi
  });

  test('fetchProductDetail melempar FoodApiException saat 404 atau status 0', () async {
    final notFoundClient = MockClient((_) async => http.Response('', 404));
    final api404 = FoodApiService(client: notFoundClient);
    expect(
      () => api404.fetchProductDetail('123456'),
      throwsA(isA<FoodApiException>()),
    );

    final emptyStatusClient = MockClient(
      (_) async => http.Response(jsonEncode({'status': 0}), 200),
    );
    final apiStatus0 = FoodApiService(client: emptyStatusClient);
    expect(
      () => apiStatus0.fetchProductDetail('123456'),
      throwsA(isA<FoodApiException>()),
    );
  });
}