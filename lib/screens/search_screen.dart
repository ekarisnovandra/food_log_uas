import 'package:flutter/material.dart';

import '../models/food_product.dart';
import '../services/food_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/food_entry_dialogs.dart';

class SearchScreen extends StatefulWidget {
  final bool indonesiaOnly;
  final ValueChanged<bool> onIndonesiaOnlyChanged;
  final void Function(FoodProduct product, int grams) onAdd;
  final ValueChanged<FoodProduct> onOpenDetail;

  const SearchScreen({
    super.key,
    required this.indonesiaOnly,
    required this.onIndonesiaOnlyChanged,
    required this.onAdd,
    required this.onOpenDetail,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _queryController = TextEditingController();
  final _api = FoodApiService();
  Future<List<FoodProduct>>? _results;
  String _query = '';

  @override
  void didUpdateWidget(covariant SearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.indonesiaOnly != widget.indonesiaOnly) {
      final activeQuery = _queryController.text.trim().isNotEmpty
          ? _queryController.text.trim()
          : _query;
      if (activeQuery.isNotEmpty) {
        _query = activeQuery;
        _results = _api.searchFoods(
          activeQuery,
          indonesiaOnly: widget.indonesiaOnly,
        );
      } else {
        _results = null;
      }
    }
  }

  @override
  void dispose() {
    _queryController.dispose();
    _api.dispose();
    super.dispose();
  }

  void _search([String? preset]) {
    if (preset != null) _queryController.text = preset;
    final query = _queryController.text.trim();
    FocusScope.of(context).unfocus();
    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan nama makanan untuk mencari.')),
      );
      return;
    }
    setState(() {
      _query = query;
      _results = _api.searchFoods(
        query,
        indonesiaOnly: widget.indonesiaOnly,
      );
    });
  }

  Future<void> _showPortionDialog(FoodProduct product) async {
    final grams = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => FoodPortionSheet(product: product),
    );
    if (mounted && grams != null) widget.onAdd(product, grams);
  }

  Future<void> _showManualDialog() async {
    final result = await showDialog<ManualFoodResult>(
      context: context,
      builder: (_) => const ManualFoodDialog(),
    );
    if (mounted && result != null) widget.onAdd(result.product, result.grams);
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 114),
        children: [
          PageHeader(
            eyebrow: 'Menu utama',
            title: 'Cari makanan',
            subtitle: 'Temukan produk, cek nutrisinya, lalu catat porsimu.',
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.softGreen,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.heroBorder),
              ),
              child: const Text(
                'OFF v2',
                style: TextStyle(
                  color: AppColors.darkGreen,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              children: [
                const Icon(
                  Icons.search_rounded,
                  color: AppColors.green,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _queryController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _search(),
                    decoration: const InputDecoration(
                      hintText: 'Cari Indomie, susu, biskuit...',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.filled(
                  tooltip: 'Mulai pencarian',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: Colors.white,
                    shape: const CircleBorder(),
                    minimumSize: const Size(38, 38),
                  ),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                  onPressed: _search,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: widget.indonesiaOnly,
              activeTrackColor: AppColors.green,
              onChanged: widget.onIndonesiaOnlyChanged,
              title: const Text(
                'Produk di Indonesia',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: AppColors.ink,
                ),
              ),
              subtitle: Text(
                widget.indonesiaOnly
                    ? 'Hanya produk terdaftar untuk Indonesia'
                    : 'Cari produk dari seluruh dunia',
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'COBA CARI',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.secondary,
              fontSize: 11,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 9),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final term in ['Indomie', 'Susu', 'Biskuit', 'Kopi', 'Sambal'])
                ActionChip(
                  backgroundColor: AppColors.card,
                  side: const BorderSide(color: AppColors.line),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                  label: Text(
                    term,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: () => _search(term),
                ),
            ],
          ),
          const SizedBox(height: 16),
          DashedActionButton(
            icon: Icons.edit_note_rounded,
            label: 'Tambah makanan rumahan secara manual',
            onTap: _showManualDialog,
          ),
          const SizedBox(height: 22),
          _buildResults(),
          const SizedBox(height: 16),
          const Text(
            'Data produk: Open Food Facts (ODbL). Nama Indonesia dan informasi '
            'gizi ditampilkan jika tersedia. Angka gizi umumnya per 100 g.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.secondary,
              fontSize: 11.5,
              height: 1.5,
            ),
          ),
        ],
      );

  Widget _buildResults() {
    if (_results == null) {
      return const EmptyState(
        icon: Icons.manage_search_rounded,
        title: 'Mau makan apa hari ini?',
        description: 'Ketik nama produk atau pilih contoh pencarian di atas. '
            'Pencarian dilakukan setelah kamu menekan Cari.',
      );
    }
    return FutureBuilder<List<FoodProduct>>(
      future: _results,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const AppCard(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  CircularProgressIndicator.adaptive(),
                  SizedBox(height: 15),
                  Text(
                    'Mencari produk...',
                    style: TextStyle(color: AppColors.secondary),
                  ),
                ],
              ),
            ),
          );
        }
        if (snapshot.hasError) {
          return EmptyState(
            icon: Icons.wifi_off_rounded,
            title: 'Pencarian belum berhasil',
            description: '${snapshot.error}',
            action: OutlinedButton.icon(
              onPressed: () => _search(_query),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba lagi'),
            ),
          );
        }
        final products = snapshot.data ?? <FoodProduct>[];
        if (products.isEmpty) {
          return EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Tidak ada hasil',
            description: widget.indonesiaOnly
                ? 'Coba nama merek lain, matikan filter Indonesia, atau tambah manual.'
                : 'Coba kata kunci lain atau tambah manual.',
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeading(
              title: 'Hasil pencarian',
              note: '${products.length} produk untuk "$_query" • per 100 g',
            ),
            const SizedBox(height: 12),
            ...products.map(
              (product) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FoodCard(
                  product: product,
                  onTap: () => widget.onOpenDetail(product),
                  onAdd: () => _showPortionDialog(product),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
