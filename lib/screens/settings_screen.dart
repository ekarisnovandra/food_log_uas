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
        padding: const EdgeInsets.fromLTRB(20, 25, 20, 115),
        children: [
          const PageHeader(
            eyebrow: 'Preferensi aplikasi',
            title: 'Pengaturan',
            subtitle: 'Atur target harian, pencarian, dan sumber data FoodLog.',
          ),
          const SizedBox(height: 24),
          const SectionHeading(title: 'Target harian'),
          const SizedBox(height: 13),
          InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: onOpenGoals,
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: AppColors.softGreen,
                    child: Icon(
                      Icons.track_changes_rounded,
                      color: AppColors.green,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Target Kalori & Protein',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${goals.preset.label} • ${goals.caloriesTarget} kkal / ${goals.proteinTarget} g protein',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: AppColors.secondary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeading(title: 'Pencarian produk'),
          const SizedBox(height: 13),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            child: SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.flag_outlined, color: AppColors.green),
              value: indonesiaOnly,
              onChanged: onIndonesiaOnlyChanged,
              activeTrackColor: AppColors.green,
              title: const Text(
                'Filter produk Indonesia',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: const Text(
                'Prioritaskan produk yang terdaftar di Indonesia',
                style: TextStyle(fontSize: 12, color: AppColors.secondary),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeading(title: 'Tentang data'),
          const SizedBox(height: 13),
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
                  description: 'Riwayat makanan dan target harian disimpan secara lokal di perangkat '
                      'ini menggunakan shared_preferences, tanpa akun.',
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
            child: Icon(icon, color: AppColors.green, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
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