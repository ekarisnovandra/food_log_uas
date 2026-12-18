import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/daily_goals.dart';
import '../models/food_product.dart';
import '../theme/app_theme.dart';
import '../utils/food_helpers.dart';
import '../widgets/common_widgets.dart';

class StatsScreen extends StatelessWidget {
  final List<FoodEntry> entries;
  final DailyGoals? goals;

  const StatsScreen({super.key, required this.entries, this.goals});

  @override
  Widget build(BuildContext context) {
    final activeGoals = goals ?? DailyGoals.defaults();
    final today = DateTime.now();
    final days = List.generate(
      7,
      (i) => DateTime(today.year, today.month, today.day - (6 - i)),
    );
    final totals =
        days.map((day) => dayCalories(entriesForDay(entries, day))).toList();
    final proteinTotals =
        days.map((day) => dayProtein(entriesForDay(entries, day))).toList();

    final weekTotal = totals.fold<double>(0, (sum, total) => sum + total);
    final weekProtein =
        proteinTotals.fold<double>(0, (sum, total) => sum + total);
    final maxCalories = math.max(1.0, totals.reduce(math.max));
    final activeDays = totals.where((total) => total > 0).length;
    final weekEntries = entries
        .where(
          (e) =>
              !e.loggedAt.isBefore(days.first) &&
              e.loggedAt.isBefore(
                DateTime(today.year, today.month, today.day + 1),
              ),
        )
        .toList();

    final targetCal = math.max(1, activeGoals.caloriesTarget);
    final highestNonToday = [
      for (var i = 0; i < days.length; i++)
        if (!sameDay(days[i], today)) totals[i],
    ].fold<double>(0, math.max);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 114),
      children: [
        const PageHeader(
          eyebrow: 'Ringkasan pekanan',
          title: 'Statistik',
          subtitle: 'Pantau pola konsumsi makanan dalam tujuh hari terakhir.',
        ),
        const SizedBox(height: 20),
        AppCard(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Rata-rata kalori 7 hari',
                          style: TextStyle(
                            color: AppColors.secondary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              formatNumber(weekTotal / 7),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 28,
                                letterSpacing: -0.8,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'kkal / hari',
                              style: TextStyle(
                                color: AppColors.secondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softGreen,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${formatNumber(weekTotal)} kkal',
                      style: const TextStyle(
                        color: AppColors.darkGreen,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 184,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < days.length; i++)
                      _CapsuleBarColumn(
                        label: shortWeekday(days[i]),
                        percent: (totals[i] / targetCal * 100).round(),
                        heightRatio: totals[i] <= 0
                            ? 0.0
                            : (totals[i] / math.max(maxCalories, targetCal.toDouble()))
                                .clamp(0.12, 1.0),
                        isToday: sameDay(days[i], today),
                        isHighDay: totals[i] > 0 &&
                            (totals[i] >= targetCal * 0.8 ||
                                totals[i] == highestNonToday),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Persentase dihitung terhadap target ${activeGoals.caloriesTarget} kkal/hari.',
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _bentoTile(
                icon: Icons.egg_alt_outlined,
                iconBg: AppColors.softOrange,
                iconColor: AppColors.orangeDark,
                accentColor: AppColors.orangeDark,
                value: '${formatNumber(weekProtein / 7, fractionDigits: 1)} g',
                title: 'Rata-rata protein',
                subtitle: 'Target ${activeGoals.proteinTarget} g/hari',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _bentoTile(
                icon: Icons.calendar_month_rounded,
                iconBg: AppColors.softGreen,
                iconColor: AppColors.darkGreen,
                accentColor: AppColors.darkGreen,
                value: '$activeDays dari 7',
                title: 'Hari tercatat',
                subtitle: '${weekEntries.length} total catatan',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Angka berasal dari catatan pribadi, bukan rekomendasi '
          'kebutuhan kalori harian. Nilai yang tidak tersedia tidak dihitung.',
          style: TextStyle(
            color: AppColors.secondary,
            fontSize: 12,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  Widget _bentoTile({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required Color accentColor,
    required String value,
    required String title,
    required String subtitle,
  }) =>
      AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: accentColor,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
      );
}

class _CapsuleBarColumn extends StatelessWidget {
  final String label;
  final int percent;
  final double heightRatio;
  final bool isToday;
  final bool isHighDay;

  const _CapsuleBarColumn({
    required this.label,
    required this.percent,
    required this.heightRatio,
    required this.isToday,
    required this.isHighDay,
  });

  @override
  Widget build(BuildContext context) {
    final barColor = isToday
        ? AppColors.lime
        : isHighDay
            ? AppColors.barActive
            : AppColors.barInactive;
    final barHeight = heightRatio == 0 ? 12.0 : 114.0 * heightRatio;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              '$percent%',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                color: isToday ? AppColors.darkGreen : AppColors.secondary,
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 114,
              width: 24,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: 22,
                  height: barHeight,
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                color: isToday ? AppColors.darkGreen : AppColors.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
