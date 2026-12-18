import 'package:flutter/material.dart';

import '../models/daily_goals.dart';
import '../models/food_product.dart';
import '../models/food_product_detail.dart';
import '../services/food_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/food_entry_dialogs.dart';

class ProductDetailArgs {
  final FoodProduct product;
  final DailyGoals goals;
  final bool allowAddPortion;

  const ProductDetailArgs({
    required this.product,
    required this.goals,
    this.allowAddPortion = true,
  });
}

class LoggedPortionResult {
  final FoodProduct product;
  final int grams;

  const LoggedPortionResult({
    required this.product,
    required this.grams,
  });
}

class ProductDetailScreen extends StatefulWidget {
  static const String routeName = '/product-detail';

  final ProductDetailArgs args;
  final FoodApiService? apiService;

  const ProductDetailScreen({
    super.key,
    required this.args,
    this.apiService,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late final FoodApiService _api;
  late final bool _ownsApi;
  Future<FoodProductDetail>? _detailFuture;

  int _previewGrams = 100;
  bool _expandIngredients = false;

  bool get _canFetchRemote =>
      !widget.args.product.isManual &&
      widget.args.product.code.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? FoodApiService();
    _ownsApi = widget.apiService == null;
    if (_canFetchRemote) _startFetch();
  }

  @override
  void dispose() {
    if (_ownsApi) _api.dispose();
    super.dispose();
  }

  void _startFetch() {
    setState(() {
      _detailFuture = _api.fetchProductDetail(
        widget.args.product.code,
        fallback: widget.args.product,
      );
    });
  }

  Future<void> _openPortionSheet(FoodProduct activeProduct) async {
    final grams = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => FoodPortionSheet(product: activeProduct),
    );
    if (!mounted || grams == null) return;
    Navigator.of(context).pop(
      LoggedPortionResult(product: activeProduct, grams: grams),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Detail Produk',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: _canFetchRemote
          ? FutureBuilder<FoodProductDetail>(
              future: _detailFuture,
              builder: (context, snapshot) {
                final detail = snapshot.data;
                final activeProduct = detail?.product ?? widget.args.product;
                final isLoading =
                    snapshot.connectionState != ConnectionState.done;
                final hasError = !isLoading && snapshot.hasError;

                return _buildBody(
                  activeProduct: activeProduct,
                  detail: detail,
                  isLoading: isLoading,
                  errorText: hasError ? snapshot.error.toString() : null,
                );
              },
            )
          : _buildBody(
              activeProduct: widget.args.product,
              detail: null,
              isLoading: false,
              errorText: null,
              isManualInfo: true,
            ),
    );
  }

  Widget _buildBody({
    required FoodProduct activeProduct,
    required FoodProductDetail? detail,
    required bool isLoading,
    required String? errorText,
    bool isManualInfo = false,
  }) =>
      Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                _buildHeroCard(activeProduct, detail),
                const SizedBox(height: 16),
                if (isLoading) _buildLoadingCard(),
                if (errorText != null) _buildErrorCard(errorText),
                if (isManualInfo) _buildManualBanner(),
                if (isLoading || errorText != null || isManualInfo)
                  const SizedBox(height: 16),
                _buildPortionSimulatorCard(activeProduct, detail),
                const SizedBox(height: 16),
                _buildNutritionTableCard(activeProduct, detail),
                if (detail != null && detail.allergens.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildAllergensCard(detail.allergens),
                ],
                if (detail?.ingredientsText != null) ...[
                  const SizedBox(height: 16),
                  _buildIngredientsCard(detail!.ingredientsText!),
                ],
                const SizedBox(height: 14),
                const Text(
                  'Sumber detail: Open Food Facts API v2 (ODbL). '
                  'Data yang tidak tersedia ditandai tanda (—).',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.secondary,
                    fontSize: 11,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          if (widget.args.allowAddPortion)
            SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                decoration: const BoxDecoration(
                  color: AppColors.card,
                  border: Border(top: BorderSide(color: AppColors.line)),
                ),
                child: FilledButton.icon(
                  onPressed: () => _openPortionSheet(activeProduct),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text(
                    'Catat Porsi Makanan Ini',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );

  Widget _buildHeroCard(FoodProduct product, FoodProductDetail? detail) {
    final imageUrl = detail?.displayImageUrl ?? product.imageUrl;
    return AppCard(
      padding: const EdgeInsets.all(16),
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: imageUrl != null
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          color: AppColors.surface,
                          alignment: Alignment.center,
                          child: const CircularProgressIndicator.adaptive(),
                        );
                      },
                      errorBuilder: (_, _, _) => _imageFallback(),
                    )
                  : _imageFallback(),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            product.name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              height: 1.25,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            product.brand,
            style: const TextStyle(
              color: AppColors.secondary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (detail?.nutriScoreGrade != null ||
              detail?.novaGroup != null ||
              detail?.quantity != null ||
              detail?.servingSize != null) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (detail?.nutriScoreGrade != null)
                  _nutriScoreChip(detail!.nutriScoreGrade!),
                if (detail?.novaGroup != null) _novaChip(detail!.novaGroup!),
                if (detail?.quantity != null)
                  _metaChip(Icons.inventory_2_outlined, detail!.quantity!),
                if (detail?.servingSize != null)
                  _metaChip(
                    Icons.restaurant_rounded,
                    'Saji: ${detail!.servingSize!}',
                  ),
              ],
            ),
          ],
          if (detail != null && detail.categories.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              detail.categories.join(' • '),
              style: const TextStyle(color: AppColors.secondary, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Widget _imageFallback() => Container(
        color: AppColors.softGreen,
        alignment: Alignment.center,
        child: const Icon(
          Icons.fastfood_outlined,
          size: 48,
          color: AppColors.green,
        ),
      );

  Widget _buildLoadingCard() => const AppCard(
        padding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Row(
          children: [
            CircularProgressIndicator.adaptive(),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                'Mengambil detail nutrisi lengkap, komposisi, dan alergen...',
                style: TextStyle(color: AppColors.secondary, fontSize: 13),
              ),
            ),
          ],
        ),
      );

  Widget _buildErrorCard(String errorText) => EmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'Detail tambahan belum termuat',
        description: '$errorText\nData gizi dasar tetap bisa kamu gunakan.',
        action: OutlinedButton.icon(
          onPressed: _startFetch,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Coba lagi'),
        ),
      );

  Widget _buildManualBanner() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.softGreen,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.heroBorder),
        ),
        child: const Row(
          children: [
            Icon(Icons.edit_note_rounded, color: AppColors.darkGreen),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Produk ini berasal dari input manual, sehingga data yang '
                'ditampilkan adalah estimasi kalori dan protein yang kamu masukkan.',
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _buildPortionSimulatorCard(
    FoodProduct product,
    FoodProductDetail? detail,
  ) {
    final goals = widget.args.goals;
    final calPortion = product.caloriesPer100g == null
        ? null
        : product.caloriesPer100g! * _previewGrams / 100;
    final protPortion = product.proteinPer100g == null
        ? null
        : product.proteinPer100g! * _previewGrams / 100;
    final calShare = calPortion == null || goals.caloriesTarget <= 0
        ? null
        : (calPortion / goals.caloriesTarget * 100);
    final protShare = protPortion == null || goals.proteinTarget <= 0
        ? null
        : (protPortion / goals.proteinTarget * 100);

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Simulasi Porsi & Target',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15.5,
                    color: AppColors.ink,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.softGreen,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$_previewGrams g',
                  style: const TextStyle(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final preset in const [50, 100, 150, 200])
                ChoiceChip(
                  label: Text('$preset g'),
                  selected: _previewGrams == preset,
                  backgroundColor: AppColors.card,
                  selectedColor: AppColors.softGreen,
                  side: BorderSide(
                    color: _previewGrams == preset
                        ? AppColors.green
                        : AppColors.line,
                  ),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _previewGrams == preset
                        ? AppColors.darkGreen
                        : AppColors.secondary,
                  ),
                  onSelected: (_) => setState(() => _previewGrams = preset),
                ),
            ],
          ),
          Slider(
            value: _previewGrams.toDouble(),
            min: 10,
            max: 500,
            divisions: 49,
            activeColor: AppColors.green,
            onChanged: (v) => setState(() => _previewGrams = v.round()),
          ),
          Row(
            children: [
              Expanded(
                child: _goalImpactTile(
                  label: 'Kalori',
                  value: calPortion == null
                      ? '—'
                      : '${calPortion.round()} kkal',
                  sharePercent: calShare,
                  targetLabel: '${goals.caloriesTarget} kkal',
                  color: AppColors.lime,
                  trackColor: AppColors.softGreen,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _goalImpactTile(
                  label: 'Protein',
                  value: protPortion == null
                      ? '—'
                      : '${protPortion.toStringAsFixed(1)} g',
                  sharePercent: protShare,
                  targetLabel: '${goals.proteinTarget} g',
                  color: AppColors.orange,
                  trackColor: AppColors.softOrange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _goalImpactTile({
    required String label,
    required String value,
    required double? sharePercent,
    required String targetLabel,
    required Color color,
    required Color trackColor,
  }) =>
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: AppColors.secondary, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 17,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: sharePercent == null
                    ? 0
                    : (sharePercent / 100).clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: trackColor,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              sharePercent == null
                  ? 'Data belum tersedia'
                  : '${sharePercent.round()}% dari target $targetLabel',
              style: const TextStyle(color: AppColors.secondary, fontSize: 11),
            ),
          ],
        ),
      );

  Widget _buildNutritionTableCard(
    FoodProduct product,
    FoodProductDetail? detail,
  ) =>
      AppCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informasi Nilai Gizi',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15.5,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(
                  flex: 4,
                  child: Text(
                    'Komponen',
                    style: TextStyle(
                      color: AppColors.secondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Expanded(
                  flex: 3,
                  child: Text(
                    'Per 100 g',
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: AppColors.secondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Per $_previewGrams g',
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: AppColors.darkGreen,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 18, color: AppColors.line),
            _nutritionRow(
              'Energi',
              product.caloriesPer100g,
              'kkal',
              decimals: 0,
            ),
            _nutritionRow('Protein', product.proteinPer100g, 'g'),
            if (detail != null) ...[
              _nutritionRow('Karbohidrat', detail.carbsPer100g, 'g'),
              _nutritionRow('Lemak total', detail.fatPer100g, 'g'),
              _nutritionRow('Gula', detail.sugarsPer100g, 'g'),
              _nutritionRow('Serat', detail.fiberPer100g, 'g'),
              _nutritionRow('Garam', detail.saltPer100g, 'g', decimals: 2),
              _nutritionRow(
                'Natrium',
                detail.sodiumPer100g == null
                    ? null
                    : detail.sodiumPer100g! * 1000,
                'mg',
                decimals: 0,
              ),
            ],
          ],
        ),
      );

  Widget _nutritionRow(
    String label,
    double? per100g,
    String unit, {
    int decimals = 1,
  }) {
    final portion = per100g == null ? null : per100g * _previewGrams / 100;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              _fmtNum(per100g, unit: unit, decimals: decimals),
              textAlign: TextAlign.end,
              style: const TextStyle(color: AppColors.secondary),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              _fmtNum(portion, unit: unit, decimals: decimals),
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllergensCard(List<String> allergens) => AppCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.danger,
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(
                  'Alergen Terdeteksi',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in allergens)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softDanger,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      item,
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );

  Widget _buildIngredientsCard(String text) {
    final isLong = text.length > 180;
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Komposisi',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            maxLines: isLong && !_expandIngredients ? 4 : null,
            overflow: isLong && !_expandIngredients
                ? TextOverflow.ellipsis
                : TextOverflow.visible,
            style: const TextStyle(
              color: AppColors.secondary,
              fontSize: 13.5,
              height: 1.5,
            ),
          ),
          if (isLong) ...[
            const SizedBox(height: 6),
            TextButton(
              onPressed: () =>
                  setState(() => _expandIngredients = !_expandIngredients),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 32),
                foregroundColor: AppColors.darkGreen,
              ),
              child: Text(
                _expandIngredients ? 'Ringkas' : 'Lihat selengkapnya',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _nutriScoreChip(String grade) {
    final color = switch (grade) {
      'a' => const Color(0xFF038141),
      'b' => AppColors.lime,
      'c' => const Color(0xFFB58900),
      'd' => AppColors.orangeDark,
      _ => AppColors.danger,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'Nutri-Score ${grade.toUpperCase()}',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _novaChip(int group) => _metaChip(
        Icons.science_outlined,
        'NOVA $group',
      );

  Widget _metaChip(IconData icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.softGreen,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppColors.darkGreen),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.darkGreen,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );

  String _fmtNum(double? value, {required String unit, int decimals = 1}) {
    if (value == null) return '—';
    return '${value.toStringAsFixed(decimals)} $unit';
  }
}
