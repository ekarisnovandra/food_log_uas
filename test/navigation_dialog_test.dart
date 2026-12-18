import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodlog/main.dart';
import 'package:foodlog/models/daily_goals.dart';
import 'package:foodlog/models/food_product.dart';
import 'package:foodlog/services/food_storage.dart';

class _InMemoryStorage implements FoodStorage {
  final List<FoodEntry> savedEntries = [];
  bool onlyIndonesia = true;
  DailyGoals _goals = DailyGoals.defaults();

  @override
  Future<List<FoodEntry>> loadEntries() async => List.of(savedEntries);

  @override
  Future<bool> loadIndonesiaOnly() async => onlyIndonesia;

  @override
  Future<void> saveEntries(List<FoodEntry> entries) async {
    savedEntries
      ..clear()
      ..addAll(entries);
  }

  @override
  Future<void> saveIndonesiaOnly(bool value) async {
    onlyIndonesia = value;
  }

  @override
  Future<DailyGoals> loadGoals() async => _goals;

  @override
  Future<void> saveGoals(DailyGoals goals) async {
    _goals = goals;
  }
}

void main() {
  testWidgets('Navigasi utama dan dialog manual dapat ditutup dengan aman',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: FoodLogHomePage(storage: _InMemoryStorage())),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Halo, selamat'), findsOneWidget);

    await tester.tap(find.byTooltip('Cari dan catat makanan'));
    await tester.pumpAndSettle();
    expect(find.text('Produk di Indonesia'), findsOneWidget);

    await tester.tap(find.text('Tambah makanan rumahan secara manual'));
    await tester.pumpAndSettle();
    expect(find.text('Makanan manual'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Makanan manual'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}