import 'food_product.dart';

/// Detail lengkap produk dari Open Food Facts API v2.
class FoodProductDetail {
  final FoodProduct product;
  final double? carbsPer100g;
  final double? fatPer100g;
  final double? sugarsPer100g;
  final double? fiberPer100g;
  final double? saltPer100g;
  final double? sodiumPer100g; // gram per 100 g (format Open Food Facts)
  final String? quantity;
  final String? servingSize;
  final String? nutriScoreGrade; // a–e
  final int? novaGroup; // 1–4
  final String? ingredientsText;
  final List<String> allergens;
  final List<String> categories;
  final String? imageFrontUrl;

  const FoodProductDetail({
    required this.product,
    required this.carbsPer100g,
    required this.fatPer100g,
    required this.sugarsPer100g,
    required this.fiberPer100g,
    required this.saltPer100g,
    required this.sodiumPer100g,
    required this.quantity,
    required this.servingSize,
    required this.nutriScoreGrade,
    required this.novaGroup,
    required this.ingredientsText,
    required this.allergens,
    required this.categories,
    required this.imageFrontUrl,
  });

  String? get displayImageUrl => imageFrontUrl ?? product.imageUrl;

  bool get hasExtendedNutrition =>
      carbsPer100g != null ||
      fatPer100g != null ||
      sugarsPer100g != null ||
      fiberPer100g != null ||
      saltPer100g != null ||
      sodiumPer100g != null;

  double? scale(double? per100g, int grams) =>
      per100g == null ? null : per100g * grams / 100;

  factory FoodProductDetail.fromJson(
    Map<String, dynamic> json, {
    FoodProduct? fallback,
  }) {
    final parsedBase = FoodProduct.fromJson(json);
    final mergedProduct = fallback == null
        ? parsedBase
        : FoodProduct(
            code: parsedBase.code.isNotEmpty ? parsedBase.code : fallback.code,
            name: parsedBase.name != 'Produk tanpa nama'
                ? parsedBase.name
                : fallback.name,
            brand: parsedBase.brand != 'Merek tidak tersedia'
                ? parsedBase.brand
                : fallback.brand,
            caloriesPer100g:
                parsedBase.caloriesPer100g ?? fallback.caloriesPer100g,
            proteinPer100g: parsedBase.proteinPer100g ?? fallback.proteinPer100g,
            imageUrl: parsedBase.imageUrl ?? fallback.imageUrl,
          );

    final rawNutriments = json['nutriments'];
    final nutriments = rawNutriments is Map
        ? Map<String, dynamic>.from(rawNutriments)
        : <String, dynamic>{};

    final rawGrade = _text(json['nutriscore_grade']).toLowerCase();
    final validGrade =
        const {'a', 'b', 'c', 'd', 'e'}.contains(rawGrade) ? rawGrade : null;

    final rawNova = json['nova_group'];
    final parsedNova = rawNova is num
        ? rawNova.toInt()
        : int.tryParse(rawNova?.toString() ?? '');
    final validNova =
        parsedNova != null && parsedNova >= 1 && parsedNova <= 4
            ? parsedNova
            : null;

    final ingredients = [
      _text(json['ingredients_text_id']),
      _text(json['ingredients_text']),
      _text(json['ingredients_text_en']),
    ].firstWhere((value) => value.isNotEmpty, orElse: () => '');

    final imageFront = _text(json['image_front_url']);
    final quantity = _text(json['quantity']);
    final serving = _text(json['serving_size']);

    return FoodProductDetail(
      product: mergedProduct,
      carbsPer100g: _number(nutriments['carbohydrates_100g']),
      fatPer100g: _number(nutriments['fat_100g']),
      sugarsPer100g: _number(nutriments['sugars_100g']),
      fiberPer100g: _number(nutriments['fiber_100g']),
      saltPer100g: _number(nutriments['salt_100g']),
      sodiumPer100g: _number(nutriments['sodium_100g']),
      quantity: quantity.isEmpty ? null : quantity,
      servingSize: serving.isEmpty ? null : serving,
      nutriScoreGrade: validGrade,
      novaGroup: validNova,
      ingredientsText: ingredients.isEmpty ? null : ingredients,
      allergens: _cleanTags(json['allergens_tags']),
      categories: _cleanTags(json['categories_tags'], maxItems: 3),
      imageFrontUrl: imageFront.startsWith('https://') ? imageFront : null,
    );
  }

  static String _text(Object? value) => value?.toString().trim() ?? '';

  static double? _number(Object? value) {
    final number = value is num
        ? value.toDouble()
        : double.tryParse(value?.toString() ?? '');
    if (number == null || !number.isFinite || number < 0) return null;
    return number;
  }

  static List<String> _cleanTags(Object? raw, {int maxItems = 10}) {
    if (raw is! List) return const [];
    final seen = <String>{};
    final result = <String>[];
    final prefix = RegExp(r'^[a-z]{2}:');

    for (final item in raw) {
      final cleaned = item
          .toString()
          .trim()
          .replaceFirst(prefix, '')
          .replaceAll('-', ' ')
          .trim();
      if (cleaned.isEmpty) continue;
      final label = cleaned[0].toUpperCase() + cleaned.substring(1);
      if (seen.add(label.toLowerCase())) {
        result.add(label);
        if (result.length >= maxItems) break;
      }
    }
    return result;
  }
}