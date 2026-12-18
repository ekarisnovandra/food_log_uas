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

  const HomeScreen({
    super.key,
    required this.entries,
    required this.goals,
    required this.openSearch,
    required this.openLog,
    required this.onOpenGoals,
  });

  @override
  Widget build(BuildContext context) {
    final today = entriesForDay(entries, DateTime.now());
    final recent = today.take(3).toList();
    final todayCal = dayCalories(today);
    final todayProt = dayProtein(today);
    final calProgress = goals.caloriesProgress(todayCal);
    final protProgress = goals.proteinProgress(todayProt);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 115),
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.green,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(Icons.spa_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 11),
            const Text(
              'FoodLog',
              style: TextStyle(
                fontSize: 23,
                letterSpacing: -.5,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
            const Spacer(),
            const CircleAvatar(
              radius: 19,
              backgroundColor: AppColors.softGreen,
              child: Icon(
                Icons.restaurant_menu_rounded,
                color: AppColors.green,
                size: 20,
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text(
          dateLabel(DateTime.now()),
          style: const TextStyle(color: AppColors.secondary, fontSize: 12),
        ),
        const SizedBox(height: 6),
        Text(
          'Yuk, catat makanmu!',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 7),
        const Text(
          'Setiap pilihan kecil berarti untuk kebiasaan sehat.',
          style: TextStyle(color: AppColors.secondary, height: 1.5),
        ),
        const SizedBox(height: 24),
        InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onOpenGoals,
          child: Container(
            padding: const EdgeInsets.all(23),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF23895A), Color(0xFF125B40)],
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: Color(0xFFDBF5E4),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'RINGKASAN HARI INI',
                      style: TextStyle(
                        color: Color(0xFFDBF5E4),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${today.length} catatan',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 23),
                Row(
                  children: [
                    Expanded(
                      child: _heroStat(
                        formatNumber(todayCal),
                        'kkal dari ${goals.caloriesTarget}',
                        calProgress,
                        const Color(0xFFB7F0CA),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(width: 1, height: 64, color: Colors.white24),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _heroStat(
                        formatNumber(todayProt, fractionDigits: 1),
                        'g protein dari ${goals.proteinTarget} g',
                        protProgress,
                        const Color(0xFFFFD699),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Row(
                  children: [
                    Icon(Icons.tune_rounded, size: 13, color: Color(0xFFDAEEE1)),
                    SizedBox(width: 5),
                    Text(
                      'Ketuk kartu untuk atur target harian',
                      style: TextStyle(color: Color(0xFFDAEEE1), fontSize: 11),
                    ),
                  ],
                ),
                if (hasMissingNutrition(today)) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Ada nutrisi yang tidak tersedia; total hanya estimasi parsial.',
                    style: TextStyle(color: Color(0xFFDAEEE1), fontSize: 11),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 19),
        InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: openSearch,
          child: const AppCard(
            color: Color(0xFFFFF4E6),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: Color(0xFFFFE3C3),
                  child: Icon(
                    Icons.add_rounded,
                    color: Color(0xFFA7631B),
                    size: 29,
                  ),
                ),
                SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Catat makanan baru',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Cari makanan atau tambahkan manual',
                        style: TextStyle(
                          color: AppColors.secondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Color(0xFFA7631B),
                  size: 16,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 29),
        SectionHeading(
          title: 'Terakhir dicatat',
          note: 'Makanan yang kamu konsumsi hari ini',
          trailing: TextButton(
            onPressed: openLog,
            child: const Text('Lihat semua'),
          ),
        ),
        const SizedBox(height: 13),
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
              child: AppCard(
                padding: const EdgeInsets.all(15),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: AppColors.softGreen,
                      child: Icon(Icons.check_rounded, color: AppColors.green),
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
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            '${entry.grams} g • ${formatNumber(entry.calories)} kkal',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 22),
        const Text(
          'Sumber nutrisi: Open Food Facts dan input pengguna.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.secondary, fontSize: 11),
        ),
      ],
    );
  }

  Widget _heroStat(
    String number,
    String subtitle,
    double progress,
    Color barColor,
  ) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFFD7F1E0), fontSize: 11.5),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Colors.white24,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
        ],
      );
}