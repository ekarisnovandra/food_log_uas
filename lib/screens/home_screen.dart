import 'package:flutter/material.dart';

import '../models/daily_goals.dart';
import '../models/food_product.dart';
import '../theme/app_theme.dart';
import '../utils/food_helpers.dart';
import '../widgets/common_widgets.dart';

class HomeScreen extends StatelessWidget {
  final List<FoodEntry> entries;
  final DailyGoals goals;
  final VoidCallback openSearch;
  final VoidCallback openLog;
  final VoidCallback onOpenGoals;
  final ValueChanged<FoodProduct>? onOpenDetail;

  const HomeScreen({
    super.key,
    required this.entries,
    required this.goals,
    required this.openSearch,
    required this.openLog,
    required this.onOpenGoals,
    this.onOpenDetail,
  });

  String _greeting(DateTime now) {
    final hour = now.hour;
    if (hour >= 4 && hour < 11) return 'Halo, selamat pagi!';
    if (hour >= 11 && hour < 15) return 'Halo, selamat siang!';
    if (hour >= 15 && hour < 18) return 'Halo, selamat sore!';
    return 'Halo, selamat malam!';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = entriesForDay(entries, now);
    final recent = today.take(3).toList();
    final todayCal = dayCalories(today);
    final todayProt = dayProtein(today);
    final calProgress = goals.caloriesProgress(todayCal);
    final protProgress = goals.proteinProgress(todayProt);
    final remainingCal = (goals.caloriesTarget - todayCal).round();
    final calPercent = (calProgress * 100).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 114),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${dateLabel(now)} • FoodLog',
                    style: const TextStyle(
                      color: AppColors.secondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _greeting(now),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Tooltip(
              message: 'Atur target harian',
              child: Material(
                color: AppColors.card,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppColors.line),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: onOpenGoals,
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      Icons.tune_rounded,
                      color: AppColors.darkGreen,
                      size: 21,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        HeroLimeCard(
          onTap: onOpenGoals,
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'KALORI HARI INI',
                      style: TextStyle(
                        color: AppColors.darkGreen,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.arrow_outward_rounded,
                    size: 16,
                    color: AppColors.darkGreen,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              formatNumber(todayCal),
                              style: const TextStyle(
                                color: AppColors.ink,
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1.0,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '/ ${goals.caloriesTarget} kkal',
                              style: const TextStyle(
                                color: AppColors.secondary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          remainingCal >= 0
                              ? 'Sisa ${formatNumber(remainingCal)} kkal lagi'
                              : 'Melebihi target ${formatNumber(remainingCal.abs())} kkal',
                          style: const TextStyle(
                            color: AppColors.darkGreen,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  CalorieRing(
                    progress: calProgress,
                    centerText: '$calPercent%',
                  ),
                ],
              ),
              if (hasMissingNutrition(today)) ...[
                const SizedBox(height: 12),
                const Text(
                  'Ada nutrisi yang tidak tersedia; total hanya estimasi parsial.',
                  style: TextStyle(color: AppColors.secondary, fontSize: 11.5),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.softOrange,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.egg_alt_outlined,
                            color: AppColors.orangeDark,
                            size: 17,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Protein',
                          style: TextStyle(
                            color: AppColors.orangeDark,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${formatNumber(todayProt, fractionDigits: 1)} / ${goals.proteinTarget} g',
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: protProgress,
                        minHeight: 7,
                        backgroundColor: AppColors.softOrange,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppCard(
                padding: EdgeInsets.zero,
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(22),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: openLog,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: AppColors.softGreen,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.receipt_long_rounded,
                                  color: AppColors.darkGreen,
                                  size: 17,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Catatan',
                                style: TextStyle(
                                  color: AppColors.darkGreen,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${today.length} makanan',
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w900,
                              fontSize: 17,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            'Mode ${goals.preset.label}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.secondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        AppCard(
          padding: EdgeInsets.zero,
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(22),
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: openSearch,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.softGreen,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        color: AppColors.green,
                        size: 27,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Catat makanan baru',
                            style: TextStyle(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Cari makanan atau tambahkan manual',
                            style: TextStyle(
                              color: AppColors.secondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: AppColors.secondary,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 26),
        SectionHeading(
          title: 'Terakhir dicatat',
          note: 'Makanan yang kamu konsumsi hari ini',
          trailing: TextButton(
            onPressed: openLog,
            child: const Text('Lihat semua'),
          ),
        ),
        const SizedBox(height: 12),
        if (recent.isEmpty)
          EmptyState(
            icon: Icons.no_meals_outlined,
            title: 'Belum ada catatan hari ini',
            description: 'Mulai dari makanan pertamamu hari ini.',
            action: FilledButton.icon(
              onPressed: openSearch,
              icon: const Icon(Icons.search_rounded),
              label: const Text('Cari makanan'),
            ),
          )
        else
          ...recent.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _RecentEntryCard(
                entry: entry,
                onTap: onOpenDetail == null
                    ? null
                    : () => onOpenDetail!(entry.product),
              ),
            ),
          ),
        const SizedBox(height: 18),
        const Text(
          'Sumber nutrisi: Open Food Facts dan input pengguna.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.secondary, fontSize: 11.5),
        ),
      ],
    );
  }
}

class _RecentEntryCard extends StatelessWidget {
  final FoodEntry entry;
  final VoidCallback? onTap;

  const _RecentEntryCard({required this.entry, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isManual = entry.product.isManual;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 21,
                  backgroundColor: AppColors.softGreen,
                  child: Icon(
                    isManual
                        ? Icons.edit_note_rounded
                        : Icons.restaurant_rounded,
                    color: AppColors.green,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${entry.grams} g • '
                        '${entry.product.caloriesPer100g == null ? '—' : formatNumber(entry.calories)} kkal • '
                        '${entry.product.proteinPer100g == null ? '—' : formatNumber(entry.protein, fractionDigits: 1)} g protein',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softGreen,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    isManual ? 'Manual' : 'Produk',
                    style: const TextStyle(
                      color: AppColors.darkGreen,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
