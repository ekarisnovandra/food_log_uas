enum GoalPreset {
  deficit,
  maintenance,
  leanBulk,
  custom;

  String get label => switch (this) {
        GoalPreset.deficit => 'Defisit',
        GoalPreset.maintenance => 'Maintenance',
        GoalPreset.leanBulk => 'Lean Bulk',
        GoalPreset.custom => 'Kustom',
      };

  String get description => switch (this) {
        GoalPreset.deficit => 'Turun berat badan bertahap (~-400 kkal)',
        GoalPreset.maintenance => 'Menjaga berat badan saat ini',
        GoalPreset.leanBulk => 'Naik massa otot bertahap (~+250 kkal)',
        GoalPreset.custom => 'Atur kalori & protein sesuai kebutuhanmu',
      };

  int get calorieDelta => switch (this) {
        GoalPreset.deficit => -400,
        GoalPreset.maintenance => 0,
        GoalPreset.leanBulk => 250,
        GoalPreset.custom => 0,
      };

  double get proteinPerKg => switch (this) {
        GoalPreset.deficit => 2.0,
        GoalPreset.maintenance => 1.6,
        GoalPreset.leanBulk => 1.8,
        GoalPreset.custom => 1.6,
      };

  static GoalPreset fromName(String? raw) => GoalPreset.values.firstWhere(
        (item) => item.name == raw,
        orElse: () => GoalPreset.custom,
      );
}

enum ActivityLevel {
  sedentary,
  light,
  moderate,
  active,
  veryActive;

  String get label => switch (this) {
        ActivityLevel.sedentary => 'Minim gerak',
        ActivityLevel.light => 'Ringan (1–3x/mgg)',
        ActivityLevel.moderate => 'Sedang (3–5x/mgg)',
        ActivityLevel.active => 'Aktif (6–7x/mgg)',
        ActivityLevel.veryActive => 'Sangat aktif',
      };

  double get multiplier => switch (this) {
        ActivityLevel.sedentary => 1.2,
        ActivityLevel.light => 1.375,
        ActivityLevel.moderate => 1.55,
        ActivityLevel.active => 1.725,
        ActivityLevel.veryActive => 1.9,
      };
}

/// Target kalori dan protein harian yang disimpan di perangkat.
class DailyGoals {
  static const int minCalories = 1000;
  static const int maxCalories = 5000;
  static const int minProtein = 20;
  static const int maxProtein = 300;

  final int caloriesTarget;
  final int proteinTarget;
  final GoalPreset preset;
  final DateTime updatedAt;

  const DailyGoals({
    required this.caloriesTarget,
    required this.proteinTarget,
    required this.preset,
    required this.updatedAt,
  });

  factory DailyGoals.defaults() => DailyGoals(
        caloriesTarget: 2000,
        proteinTarget: 100,
        preset: GoalPreset.maintenance,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(0),
      );

  DailyGoals copyWith({
    int? caloriesTarget,
    int? proteinTarget,
    GoalPreset? preset,
    DateTime? updatedAt,
  }) =>
      DailyGoals(
        caloriesTarget: caloriesTarget ?? this.caloriesTarget,
        proteinTarget: proteinTarget ?? this.proteinTarget,
        preset: preset ?? this.preset,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  double caloriesProgress(double consumed) =>
      caloriesTarget <= 0 ? 0 : (consumed / caloriesTarget).clamp(0.0, 1.0);

  double proteinProgress(double consumed) =>
      proteinTarget <= 0 ? 0 : (consumed / proteinTarget).clamp(0.0, 1.0);

  /// Persentase kalori yang berasal dari target protein (1 g protein = 4 kkal).
  double get proteinCalorieShare => caloriesTarget <= 0
      ? 0
      : ((proteinTarget * 4) / caloriesTarget * 100).clamp(0.0, 100.0);

  /// Menghitung rekomendasi target menggunakan rumus Mifflin-St Jeor.
  static DailyGoals calculateRecommended({
    required bool isMale,
    required int age,
    required double heightCm,
    required double weightKg,
    required ActivityLevel activity,
    required GoalPreset preset,
  }) {
    final bmr = (10 * weightKg) +
        (6.25 * heightCm) -
        (5 * age) +
        (isMale ? 5 : -161);
    final tdee = bmr * activity.multiplier;
    final rawCalories = tdee + preset.calorieDelta;
    final roundedCalories =
        ((rawCalories / 50).round() * 50).clamp(minCalories, maxCalories);
    final rawProtein = weightKg * preset.proteinPerKg;
    final roundedProtein =
        ((rawProtein / 5).round() * 5).clamp(minProtein, maxProtein);

    return DailyGoals(
      caloriesTarget: roundedCalories,
      proteinTarget: roundedProtein,
      preset: preset,
      updatedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'caloriesTarget': caloriesTarget,
        'proteinTarget': proteinTarget,
        'preset': preset.name,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory DailyGoals.fromJson(Map<String, dynamic> json) {
    final rawCal = json['caloriesTarget'];
    final rawProt = json['proteinTarget'];
    final parsedCal = rawCal is num
        ? rawCal.round()
        : int.tryParse(rawCal?.toString() ?? '') ?? 2000;
    final parsedProt = rawProt is num
        ? rawProt.round()
        : int.tryParse(rawProt?.toString() ?? '') ?? 100;
    final parsedDate = DateTime.tryParse(json['updatedAt']?.toString() ?? '');

    return DailyGoals(
      caloriesTarget: parsedCal.clamp(minCalories, maxCalories),
      proteinTarget: parsedProt.clamp(minProtein, maxProtein),
      preset: GoalPreset.fromName(json['preset']?.toString()),
      updatedAt: parsedDate ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}