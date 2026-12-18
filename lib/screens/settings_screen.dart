import 'package:flutter/material.dart';

import '../models/daily_goals.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatelessWidget {
  final bool indonesiaOnly;
  final ValueChanged<bool> onIndonesiaOnlyChanged;
  final DailyGoals goals;
  final VoidCallback onOpenGoals;

  const SettingsScreen({
    super.key,
    required this.indonesiaOnly,
    required this.onIndonesiaOnlyChanged,
    required this.goals,
    required this.onOpenGoals,
  });

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 114),
        children: [
          const PageHeader(
            eyebrow: 'Preferensi aplikasi',
            title: 'Pengaturan',
            subtitle: 'Atur target harian, pencarian, dan sumber data FoodLog.',
          ),
          const SizedBox(height: 22),
          const SectionHeading(title: 'Target harian'),
          const SizedBox(height: 12),
          HeroLimeCard(
            onTap: onOpenGoals,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            radius: 22,
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.track_changes_rounded,
                    color: AppColors.darkGreen,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Target Kalori & Protein',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${goals.preset.label} • ${goals.caloriesTarget} kkal / ${goals.proteinTarget} g protein',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: AppColors.darkGreen,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeading(title: 'Pencarian produk'),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
            child: SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              secondary: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.softGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.flag_outlined,
                  color: AppColors.darkGreen,
                  size: 20,
                ),
              ),
              value: indonesiaOnly,
              onChanged: onIndonesiaOnlyChanged,
              activeTrackColor: AppColors.green,
              title: const Text(
                'Filter produk Indonesia',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              subtitle: const Text(
                'Hanya produk terdaftar untuk Indonesia',
                style: TextStyle(fontSize: 12, color: AppColors.secondary),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeading(title: 'Tentang data'),
          const SizedBox(height: 12),
          const AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoRow(
                  icon: Icons.language_rounded,
                  title: 'Bahasa Indonesia',
                  description: 'Tampilan aplikasi berbahasa Indonesia. Nama produk '
                      'Indonesia digunakan ketika tersedia di API.',
                ),
                Divider(height: 26, color: AppColors.line),
                _InfoRow(
                  icon: Icons.public_rounded,
                  title: 'Open Food Facts',
                  description: 'Sumber informasi produk pangan terbuka (lisensi ODbL). '
                      'Produk Indonesia tidak selalu merupakan masakan khas Indonesia.',
                ),
                Divider(height: 26, color: AppColors.line),
                _InfoRow(
                  icon: Icons.storage_rounded,
                  title: 'Catatan di perangkat',
                  description: 'Riwayat makanan dan target harian disimpan secara lokal '
                      'di perangkat ini, tanpa memerlukan akun.',
                ),
                Divider(height: 26, color: AppColors.line),
                _InfoRow(
                  icon: Icons.edit_note_rounded,
                  title: 'Makanan buatan sendiri',
                  description: 'Gunakan input manual untuk masakan rumah. '
                      'Nilai gizi manual harus diisi berdasarkan sumber kamu sendiri.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Center(
            child: Text(
              'FoodLog 3.0 • Catat makan jadi lebih mudah',
              style: TextStyle(color: AppColors.secondary, fontSize: 12),
            ),
          ),
        ],
      );
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _InfoRow({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: AppColors.softGreen,
            child: Icon(icon, color: AppColors.darkGreen, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppColors.secondary,
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
}
