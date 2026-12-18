import 'package:flutter/material.dart';

import '../models/food_product.dart';
import '../theme/app_theme.dart';
import '../utils/food_helpers.dart';
import '../widgets/common_widgets.dart';

class LogScreen extends StatefulWidget {
  final List<FoodEntry> entries;
  final ValueChanged<String> onRemove;
  final VoidCallback openSearch;
  final ValueChanged<FoodProduct> onOpenDetail;

  const LogScreen({
    super.key,
    required this.entries,
    required this.onRemove,
    required this.openSearch,
    required this.onOpenDetail,
  });

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  DateTime _day = DateTime.now();

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _day.isAfter(DateTime.now()) ? DateTime.now() : _day,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'Pilih tanggal catatan',
    );
    if (selected != null && mounted) setState(() => _day = selected);
  }

  Future<void> _confirmRemove(FoodEntry entry) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus catatan?'),
        content: Text('Hapus ${entry.product.name} dari riwayat makanan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (shouldDelete == true) widget.onRemove(entry.id);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = entriesForDay(widget.entries, _day);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 115),
      children: [
        const PageHeader(
          eyebrow: 'Diari makanan',
          title: 'Catatan makan',
          subtitle: 'Lihat konsumsi dan riwayat makananmu per hari.',
        ),
        const SizedBox(height: 22),
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(Icons.event_rounded, color: AppColors.green),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  dateLabel(_day, weekday: false),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.edit_calendar_rounded, size: 17),
                label: const Text('Ganti'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: _miniStat(
                '${formatNumber(dayCalories(filtered))} kkal',
                'Total kalori',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _miniStat(
                '${formatNumber(dayProtein(filtered), fractionDigits: 1)} g',
                'Total protein',
              ),
            ),
          ],
        ),
        const SizedBox(height: 26),
        SectionHeading(title: 'Daftar makanan', note: '${filtered.length} catatan'),
        const SizedBox(height: 13),
        if (filtered.isEmpty)
          EmptyState(
            icon: Icons.edit_note_rounded,
            title: 'Belum ada makanan',
            description: 'Tidak ada makanan yang dicatat pada tanggal ini.',
            action: FilledButton.icon(
              onPressed: widget.openSearch,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah makanan'),
            ),
          )
        else
          ...filtered.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GestureDetector(
                onTap: () => widget.onOpenDetail(entry.product),
                child: AppCard(
                  padding: const EdgeInsets.all(13),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: AppColors.softGreen,
                        child: Icon(
                          Icons.restaurant_rounded,
                          color: AppColors.green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.product.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${entry.grams} g • '
                              '${entry.product.caloriesPer100g == null ? '—' : formatNumber(entry.calories)} kkal • '
                              '${entry.product.proteinPer100g == null ? '—' : formatNumber(entry.protein, fractionDigits: 1)} g protein',
                              style: const TextStyle(
                                color: AppColors.secondary,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Hapus catatan',
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.secondary,
                        ),
                        onPressed: () => _confirmRemove(entry),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (hasMissingNutrition(filtered)) ...[
          const SizedBox(height: 8),
          const Text(
            'Catatan dengan data nutrisi kosong tidak masuk total.',
            style: TextStyle(color: AppColors.secondary, fontSize: 12),
          ),
        ],
      ],
    );
  }

  Widget _miniStat(String value, String label) => AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 19,
                color: AppColors.green,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.secondary),
            ),
          ],
        ),
      );
}