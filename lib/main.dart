import 'dart:ui';

import 'package:flutter/material.dart';

import 'models/daily_goals.dart';
import 'models/food_product.dart';
import 'screens/goal_settings_screen.dart';
import 'screens/home_screen.dart';
import 'screens/log_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/search_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/stats_screen.dart';
import 'services/food_storage.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FoodLogApp());
}

class FoodLogApp extends StatelessWidget {
  const FoodLogApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'FoodLog',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const FoodLogHomePage(),
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case GoalSettingsScreen.routeName:
              final args = settings.arguments as GoalSettingsArgs;
              return MaterialPageRoute<DailyGoals>(
                settings: settings,
                builder: (_) => GoalSettingsScreen(args: args),
              );
            case ProductDetailScreen.routeName:
              final args = settings.arguments as ProductDetailArgs;
              return MaterialPageRoute<LoggedPortionResult>(
                settings: settings,
                builder: (_) => ProductDetailScreen(args: args),
              );
            default:
              return null;
          }
        },
      );
}

/// Shell navigasi; fitur masing-masing dipisahkan di lib/screens.
class FoodLogHomePage extends StatefulWidget {
  final FoodStorage? storage;

  const FoodLogHomePage({super.key, this.storage});

  @override
  State<FoodLogHomePage> createState() => _FoodLogHomePageState();
}

class _FoodLogHomePageState extends State<FoodLogHomePage>
    with WidgetsBindingObserver {
  late final FoodStorage _storage;
  final List<bool> _visitedPages = [true, false, false, false, false];
  List<FoodEntry> _entries = [];
  DailyGoals _goals = DailyGoals.defaults();
  bool _loading = true;
  bool _indonesiaOnly = true;
  int _selectedPage = 0;

  @override
  void initState() {
    super.initState();
    _storage = widget.storage ?? FoodStorage();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      // Perbarui label tanggal dan grafik saat aplikasi dibuka kembali.
      setState(() {});
    }
  }

  Future<void> _load() async {
    try {
      final entries = await _storage.loadEntries();
      final filter = await _storage.loadIndonesiaOnly();
      final goals = await _storage.loadGoals();
      if (!mounted) return;
      setState(() {
        _entries = entries;
        _indonesiaOnly = filter;
        _goals = goals;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _notice('Data lokal tidak dapat dimuat. Periksa penyimpanan perangkat.');
      });
    }
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  double get _todayCalories => _entries
      .where((e) => _isToday(e.loggedAt))
      .fold(0, (sum, e) => sum + e.calories);

  double get _todayProtein => _entries
      .where((e) => _isToday(e.loggedAt))
      .fold(0, (sum, e) => sum + e.protein);

  Future<void> _openGoals() async {
    final updated = await Navigator.pushNamed<DailyGoals>(
      context,
      GoalSettingsScreen.routeName,
      arguments: GoalSettingsArgs(
        initialGoals: _goals,
        todayCalories: _todayCalories,
        todayProtein: _todayProtein,
      ),
    );
    if (!mounted || updated == null) return;
    setState(() => _goals = updated);
    try {
      await _storage.saveGoals(updated);
      _notice(
        'Target disimpan: ${updated.caloriesTarget} kkal & '
        '${updated.proteinTarget} g protein.',
      );
    } catch (_) {
      _notice('Gagal menyimpan target harian. Coba lagi.');
    }
  }

  Future<void> _openProductDetail(
    FoodProduct product, {
    bool allowAddPortion = true,
  }) async {
    final result = await Navigator.pushNamed<LoggedPortionResult>(
      context,
      ProductDetailScreen.routeName,
      arguments: ProductDetailArgs(
        product: product,
        goals: _goals,
        allowAddPortion: allowAddPortion,
      ),
    );
    if (!mounted || result == null) return;
    _add(result.product, result.grams);
  }

  void _notice(String message, {SnackBarAction? action}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  void _navigate(int page) {
    if (page == _selectedPage) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _selectedPage = page;
      _visitedPages[page] = true;
    });
  }

  Future<void> _save() async {
    try {
      await _storage.saveEntries(_entries);
    } catch (_) {
      _notice('Gagal menyimpan catatan. Coba lagi.');
    }
  }

  void _add(FoodProduct product, int grams) {
    final now = DateTime.now();
    setState(() {
      _entries.insert(
        0,
        FoodEntry(
          id: now.microsecondsSinceEpoch.toString(),
          product: product,
          grams: grams,
          loggedAt: now,
        ),
      );
    });
    _save();
    _notice(
      '${product.name} ($grams g) berhasil dicatat.',
      action: SnackBarAction(
        label: 'Lihat catatan',
        onPressed: () => _navigate(1),
      ),
    );
  }

  void _remove(String id) {
    setState(() => _entries.removeWhere((entry) => entry.id == id));
    _save();
    _notice('Catatan dihapus.');
  }

  Future<void> _changeFilter(bool value) async {
    setState(() => _indonesiaOnly = value);
    try {
      await _storage.saveIndonesiaOnly(value);
    } catch (_) {
      if (mounted) _notice('Pilihan filter belum tersimpan.');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return PopScope(
      canPop: _selectedPage == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selectedPage != 0) {
          _navigate(0);
        }
      },
      child: Scaffold(
        extendBody: true,
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _selectedPage,
            children: [
              HomeScreen(
                entries: _entries,
                goals: _goals,
                openSearch: () => _navigate(2),
                openLog: () => _navigate(1),
                onOpenGoals: _openGoals,
                onOpenDetail: (product) =>
                    _openProductDetail(product, allowAddPortion: false),
              ),
              if (_visitedPages[1])
                LogScreen(
                  entries: _entries,
                  onRemove: _remove,
                  openSearch: () => _navigate(2),
                  onOpenDetail: (product) =>
                      _openProductDetail(product, allowAddPortion: false),
                )
              else
                const SizedBox.shrink(),
              if (_visitedPages[2])
                SearchScreen(
                  indonesiaOnly: _indonesiaOnly,
                  onIndonesiaOnlyChanged: _changeFilter,
                  onAdd: _add,
                  onOpenDetail: (product) => _openProductDetail(product),
                )
              else
                const SizedBox.shrink(),
              if (_visitedPages[3])
                StatsScreen(entries: _entries, goals: _goals)
              else
                const SizedBox.shrink(),
              if (_visitedPages[4])
                SettingsScreen(
                  indonesiaOnly: _indonesiaOnly,
                  onIndonesiaOnlyChanged: _changeFilter,
                  goals: _goals,
                  onOpenGoals: _openGoals,
                )
              else
                const SizedBox.shrink(),
            ],
          ),
        ),
        bottomNavigationBar: _buildGlassNavBar(),
      ),
    );
  }

  Widget _buildGlassNavBar() => SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
          height: 66,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.80),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.92),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  children: [
                    _navItem(0, Icons.home_rounded, Icons.home_outlined, 'Beranda'),
                    _navItem(
                      1,
                      Icons.menu_book_rounded,
                      Icons.menu_book_outlined,
                      'Catatan',
                    ),
                    _centerCatatButton(),
                    _navItem(
                      3,
                      Icons.bar_chart_rounded,
                      Icons.bar_chart_outlined,
                      'Statistik',
                    ),
                    _navItem(
                      4,
                      Icons.settings_rounded,
                      Icons.settings_outlined,
                      'Atur',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  Widget _centerCatatButton() {
    final isActive = _selectedPage == 2;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Semantics(
        button: true,
        selected: isActive,
        label: 'Catat',
        child: Tooltip(
          message: 'Cari dan catat makanan',
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _navigate(2),
              child: Ink(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isActive
                        ? const [AppColors.green, AppColors.deepGreen]
                        : const [AppColors.greenLight, AppColors.deepGreen],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.green.withValues(alpha: 0.28),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int page, IconData activeIcon, IconData icon, String label) {
    final isActive = _selectedPage == page;
    return Expanded(
      child: Semantics(
        button: true,
        selected: isActive,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _navigate(page),
            borderRadius: BorderRadius.circular(999),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.green.withValues(alpha: 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isActive ? activeIcon : icon,
                    size: 20,
                    color: isActive ? AppColors.darkGreen : AppColors.secondary,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      height: 1.15,
                      fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                      color: isActive ? AppColors.darkGreen : AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
