import 'package:flutter_test/flutter_test.dart';
import 'package:foodlog/models/daily_goals.dart';

void main() {
  test('DailyGoals serialisasi JSON dan clamp rentang aman', () {
    final goals = DailyGoals(
      caloriesTarget: 2350,
      proteinTarget: 135,
      preset: GoalPreset.leanBulk,
      updatedAt: DateTime(2026, 12, 18),
    );
    final parsed = DailyGoals.fromJson(goals.toJson());
    expect(parsed.caloriesTarget, 2350);
    expect(parsed.proteinTarget, 135);
    expect(parsed.preset, GoalPreset.leanBulk);

    final clamped = DailyGoals.fromJson({
      'caloriesTarget': 99999,
      'proteinTarget': 5,
      'preset': 'tidak_dikenal',
    });
    expect(clamped.caloriesTarget, DailyGoals.maxCalories);
    expect(clamped.proteinTarget, DailyGoals.minProtein);
    expect(clamped.preset, GoalPreset.custom);
  });

  test('calculateRecommended Mifflin-St Jeor menghasilkan target valid', () {
    final result = DailyGoals.calculateRecommended(
      isMale: true,
      age: 21,
      heightCm: 171,
      weightKg: 66,
      activity: ActivityLevel.moderate,
      preset: GoalPreset.leanBulk,
    );
    expect(result.caloriesTarget, inInclusiveRange(2500, 3200));
    expect(result.proteinTarget, 120);
  });

  test('progress clamping tidak melebihi 1.0', () {
    final g = DailyGoals.defaults();
    expect(g.caloriesProgress(1000), 0.5);
    expect(g.caloriesProgress(4500), 1.0);
  });
}