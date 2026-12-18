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
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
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
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 114),
      children: [
        const PageHeader(
          eyebrow: 'Diari makanan',
          title: 'Catatan makan',
          subtitle: 'Lihat konsumsi dan riwayat makananmu per hari.',
        ),
        const SizedBox(height: 20),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.softGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.event_rounded,
                  color: AppColors.darkGreen,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  dateLabel(_day, weekday: false),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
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
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _miniStat(
                value: '${formatNumber(dayCalories(filtered))} kkal',
                label: 'Total kalori',
                valueColor: AppColors.darkGreen,
                icon: Icons.local_fire_department_rounded,
                iconBg: AppColors.softGreen,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _miniStat(
                value: '${formatNumber(dayProtein(filtered), fractionDigits: 1)} g',
                label: 'Total protein',
                valueColor: AppColors.orangeDark,
                icon: Icons.egg_alt_outlined,
                iconBg: AppColors.softOrange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SectionHeading(title: 'Daftar makanan', note: '${filtered.length} catatan'),
        const SizedBox(height: 12),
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
              child: AppCard(
                padding: EdgeInsets.zero,
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(22),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => widget.onOpenDetail(entry.product),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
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
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${entry.grams} g • '
                                  '${entry.product.caloriesPer100g == null ? '—' : formatNumber(entry.calories)} kkal • '
                                  '${entry.product.proteinPer100g == null ? '—' : formatNumber(entry.protein, fractionDigits: 1)} g protein',
                                  style: const TextStyle(
                                    color: AppColors.secondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Hapus catatan',
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.softDanger,
                              foregroundColor: AppColors.danger,
                            ),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                            ),
                            onPressed: () => _confirmRemove(entry),
                          ),
                        ],
                      ),
                    ),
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

  Widget _miniStat({
    required String value,
    required String label,
    required Color valueColor,
    required IconData icon,
    required Color iconBg,
  }) =>
      AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: valueColor, size: 18),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 19,
                color: valueColor,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.secondary),
            ),
          ],
        ),
      );
}
