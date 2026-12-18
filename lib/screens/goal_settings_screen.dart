import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/daily_goals.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class GoalSettingsArgs {
  final DailyGoals initialGoals;
  final double todayCalories;
  final double todayProtein;

  const GoalSettingsArgs({
    required this.initialGoals,
    required this.todayCalories,
    required this.todayProtein,
  });
}

class GoalSettingsScreen extends StatefulWidget {
  static const String routeName = '/goals';

  final GoalSettingsArgs args;

  const GoalSettingsScreen({super.key, required this.args});

  @override
  State<GoalSettingsScreen> createState() => _GoalSettingsScreenState();
}

class _GoalSettingsScreenState extends State<GoalSettingsScreen> {
  late int _calories;
  late int _protein;
  late GoalPreset _preset;
  late GoalPreset _calcPreset;

  late final TextEditingController _caloriesCtrl;
  late final TextEditingController _proteinCtrl;
  final TextEditingController _ageCtrl = TextEditingController(text: '21');
  final TextEditingController _heightCtrl = TextEditingController(text: '170');
  final TextEditingController _weightCtrl = TextEditingController(text: '65');

  bool _showCalculator = false;
  bool _isMale = true;
  ActivityLevel _activity = ActivityLevel.moderate;

  bool get _hasChanges =>
      _calories != widget.args.initialGoals.caloriesTarget ||
      _protein != widget.args.initialGoals.proteinTarget ||
      _preset != widget.args.initialGoals.preset;

  @override
  void initState() {
    super.initState();
    _calories = widget.args.initialGoals.caloriesTarget;
    _protein = widget.args.initialGoals.proteinTarget;
    _preset = widget.args.initialGoals.preset;
    _calcPreset =
        _preset == GoalPreset.custom ? GoalPreset.maintenance : _preset;
    _caloriesCtrl = TextEditingController(text: '$_calories');
    _proteinCtrl = TextEditingController(text: '$_protein');
  }

  @override
  void dispose() {
    _caloriesCtrl.dispose();
    _proteinCtrl.dispose();
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  void _syncTargets({
    required int calories,
    required int protein,
    GoalPreset? preset,
    bool updateFields = true,
  }) {
    setState(() {
      _calories =
          calories.clamp(DailyGoals.minCalories, DailyGoals.maxCalories);
      _protein = protein.clamp(DailyGoals.minProtein, DailyGoals.maxProtein);
      if (preset != null) _preset = preset;
      if (updateFields) {
        _caloriesCtrl.text = '$_calories';
        _proteinCtrl.text = '$_protein';
      }
    });
  }

  void _onPresetSelected(GoalPreset selected) {
    if (selected == GoalPreset.custom) {
      setState(() => _preset = GoalPreset.custom);
      return;
    }
    setState(() {
      _preset = selected;
      _calcPreset = selected;
    });
    // Terapkan angka referensi awal yang mudah disesuaikan ulang.
    switch (selected) {
      case GoalPreset.deficit:
        _syncTargets(calories: 1700, protein: 130, preset: selected);
      case GoalPreset.maintenance:
        _syncTargets(calories: 2000, protein: 100, preset: selected);
      case GoalPreset.leanBulk:
        _syncTargets(calories: 2450, protein: 125, preset: selected);
      case GoalPreset.custom:
        break;
    }
  }

  void _applyCalculator() {
    FocusScope.of(context).unfocus();
    final age = int.tryParse(_ageCtrl.text.trim());
    final height =
        double.tryParse(_heightCtrl.text.trim().replaceAll(',', '.'));
    final weight =
        double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.'));

    if (age == null || age < 12 || age > 100) {
      _showToast('Masukkan usia antara 12 hingga 100 tahun.');
      return;
    }
    if (height == null || height < 100 || height > 250) {
      _showToast('Masukkan tinggi badan antara 100 hingga 250 cm.');
      return;
    }
    if (weight == null || weight < 25 || weight > 250) {
      _showToast('Masukkan berat badan antara 25 hingga 250 kg.');
      return;
    }

    final result = DailyGoals.calculateRecommended(
      isMale: _isMale,
      age: age,
      heightCm: height,
      weightKg: weight,
      activity: _activity,
      preset: _calcPreset,
    );

    _syncTargets(
      calories: result.caloriesTarget,
      protein: result.proteinTarget,
      preset: _calcPreset,
    );
    _showToast(
      'Rekomendasi ${_calcPreset.label}: '
      '${_fmtInt(result.caloriesTarget)} kkal & ${result.proteinTarget} g protein.',
    );
  }

  void _resetDefaults() {
    final def = DailyGoals.defaults();
    _syncTargets(
      calories: def.caloriesTarget,
      protein: def.proteinTarget,
      preset: def.preset,
    );
    _showToast('Target dikembalikan ke default (2.000 kkal / 100 g).');
  }

  void _save() {
    FocusScope.of(context).unfocus();
    final cal = int.tryParse(_caloriesCtrl.text.trim());
    final prot = int.tryParse(_proteinCtrl.text.trim());

    if (cal == null ||
        cal < DailyGoals.minCalories ||
        cal > DailyGoals.maxCalories) {
      _showToast(
        'Target kalori harus antara ${_fmtInt(DailyGoals.minCalories)}–'
        '${_fmtInt(DailyGoals.maxCalories)} kkal.',
      );
      return;
    }
    if (prot == null ||
        prot < DailyGoals.minProtein ||
        prot > DailyGoals.maxProtein) {
      _showToast(
        'Target protein harus antara ${DailyGoals.minProtein}–'
        '${DailyGoals.maxProtein} g.',
      );
      return;
    }

    Navigator.of(context).pop(
      DailyGoals(
        caloriesTarget: cal,
        proteinTarget: prot,
        preset: _preset,
        updatedAt: DateTime.now(),
      ),
    );
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _confirmDiscard() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buang perubahan?'),
        content: const Text(
          'Perubahan target harian belum disimpan. Keluar tanpa menyimpan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Lanjut edit'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    return leave ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final previewGoals = DailyGoals(
      caloriesTarget: _calories,
      proteinTarget: _protein,
      preset: _preset,
      updatedAt: DateTime.now(),
    );

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await _confirmDiscard();
        if (leave && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          title: const Text(
            'Target Harian',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            TextButton.icon(
              onPressed: _resetDefaults,
              icon: const Icon(Icons.restart_alt_rounded, size: 18),
              label: const Text(
                'Reset',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          children: [
            _buildLivePreviewCard(previewGoals),
            const SizedBox(height: 20),
            _sectionLabel('PILIH TUJUAN'),
            const SizedBox(height: 10),
            _buildPresetGrid(),
            const SizedBox(height: 20),
            _sectionLabel('ATUR MANUAL'),
            const SizedBox(height: 10),
            _buildManualCard(
              title: 'Target Kalori Harian',
              unit: 'kkal',
              value: _calories,
              min: DailyGoals.minCalories,
              max: DailyGoals.maxCalories,
              divisions: 80,
              accentColor: AppColors.lime,
              controller: _caloriesCtrl,
              onChanged: (val) => _syncTargets(
                calories: val,
                protein: _protein,
                preset: GoalPreset.custom,
              ),
              onTyped: (val) {
                if (val != null &&
                    val >= DailyGoals.minCalories &&
                    val <= DailyGoals.maxCalories) {
                  setState(() {
                    _calories = val;
                    _preset = GoalPreset.custom;
                  });
                }
              },
            ),
            const SizedBox(height: 12),
            _buildManualCard(
              title: 'Target Protein Harian',
              unit: 'gram',
              value: _protein,
              min: DailyGoals.minProtein,
              max: DailyGoals.maxProtein,
              divisions: 56,
              accentColor: AppColors.orange,
              controller: _proteinCtrl,
              onChanged: (val) => _syncTargets(
                calories: _calories,
                protein: val,
                preset: GoalPreset.custom,
              ),
              onTyped: (val) {
                if (val != null &&
                    val >= DailyGoals.minProtein &&
                    val <= DailyGoals.maxProtein) {
                  setState(() {
                    _protein = val;
                    _preset = GoalPreset.custom;
                  });
                }
              },
            ),
            const SizedBox(height: 20),
            _buildCalculatorCard(),
            const SizedBox(height: 14),
            const Text(
              'Perhitungan menggunakan rumus Mifflin-St Jeor sebagai estimasi '
              'kebutuhan energi umum, bukan pengganti konsultasi gizi atau medis.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.secondary,
                fontSize: 11.5,
                height: 1.45,
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: const BoxDecoration(
              color: AppColors.card,
              border: Border(top: BorderSide(color: AppColors.line)),
            ),
            child: FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check_rounded),
              label: const Text(
                'Simpan Target Harian',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.green,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLivePreviewCard(DailyGoals preview) {
    final calPct = preview.caloriesProgress(widget.args.todayCalories);
    final protPct = preview.proteinProgress(widget.args.todayProtein);
    final calRemaining = (_calories - widget.args.todayCalories).round();

    return HeroLimeCard(
      padding: const EdgeInsets.all(20),
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.track_changes_rounded,
                color: AppColors.darkGreen,
                size: 18,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'PRATINJAU TARGET HARI INI',
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _preset.label,
                  style: const TextStyle(
                    color: AppColors.darkGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _previewMeter(
            label: 'Kalori',
            current: '${_fmtInt(widget.args.todayCalories.round())} kkal',
            target: '${_fmtInt(_calories)} kkal',
            progress: calPct,
            barColor: AppColors.lime,
            trackColor: Colors.white.withValues(alpha: 0.65),
          ),
          const SizedBox(height: 14),
          _previewMeter(
            label: 'Protein',
            current: '${widget.args.todayProtein.toStringAsFixed(1)} g',
            target: '$_protein g',
            progress: protPct,
            barColor: AppColors.orange,
            trackColor: Colors.white.withValues(alpha: 0.65),
          ),
          const SizedBox(height: 14),
          Text(
            calRemaining > 0
                ? 'Sisa ruang hari ini: ${_fmtInt(calRemaining)} kkal • '
                    'Kontribusi protein ~${preview.proteinCalorieShare.round()}% dari kalori'
                : 'Target kalori hari ini sudah terpenuhi (+${_fmtInt(calRemaining.abs())} kkal)',
            style: const TextStyle(
              color: AppColors.secondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _previewMeter({
    required String label,
    required String current,
    required String target,
    required double progress,
    required Color barColor,
    required Color trackColor,
  }) {
    final percent = (progress * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
              ),
            ),
            const Spacer(),
            Text(
              '$current / $target ($percent%)',
              style: const TextStyle(
                color: AppColors.secondary,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: trackColor,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }

  Widget _buildPresetGrid() => Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final item in GoalPreset.values)
            ChoiceChip(
              label: Text(item.label),
              selected: _preset == item,
              backgroundColor: AppColors.card,
              selectedColor: AppColors.softGreen,
              checkmarkColor: AppColors.darkGreen,
              side: BorderSide(
                color: _preset == item ? AppColors.green : AppColors.line,
              ),
              labelStyle: TextStyle(
                fontWeight:
                    _preset == item ? FontWeight.w800 : FontWeight.w600,
                color:
                    _preset == item ? AppColors.darkGreen : AppColors.secondary,
              ),
              onSelected: (_) => _onPresetSelected(item),
            ),
        ],
      );

  Widget _buildManualCard({
    required String title,
    required String unit,
    required int value,
    required int min,
    required int max,
    required int divisions,
    required Color accentColor,
    required TextEditingController controller,
    required ValueChanged<int> onChanged,
    required ValueChanged<int?> onTyped,
  }) =>
      AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Rentang ${_fmtInt(min)}–${_fmtInt(max)} $unit',
                        style: const TextStyle(
                          color: AppColors.secondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 112,
                  child: TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.end,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: AppColors.ink,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      suffixText: ' $unit',
                      suffixStyle: const TextStyle(
                        color: AppColors.secondary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (raw) => onTyped(int.tryParse(raw.trim())),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Slider(
              value: value.toDouble().clamp(min.toDouble(), max.toDouble()),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: divisions,
              activeColor: accentColor,
              inactiveColor: accentColor.withValues(alpha: 0.22),
              onChanged: (double v) => onChanged(v.round()),
            ),
          ],
        ),
      );

  Widget _buildCalculatorCard() => AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.softGreen,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.calculate_rounded,
                  color: AppColors.darkGreen,
                ),
              ),
              title: const Text(
                'Kalkulator Target Otomatis',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14.5,
                  color: AppColors.ink,
                ),
              ),
              subtitle: const Text(
                'Hitung dari usia, tinggi, berat & aktivitas',
                style: TextStyle(color: AppColors.secondary, fontSize: 12),
              ),
              trailing: Icon(
                _showCalculator
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
                color: AppColors.secondary,
              ),
              onTap: () => setState(() => _showCalculator = !_showCalculator),
            ),
            if (_showCalculator)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(height: 20, color: AppColors.line),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: true, label: Text('Laki-laki')),
                        ButtonSegment(value: false, label: Text('Perempuan')),
                      ],
                      selected: {_isMale},
                      onSelectionChanged: (set) =>
                          setState(() => _isMale = set.first),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _metricField('Usia', 'th', _ageCtrl,
                              decimal: false),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _metricField('Tinggi', 'cm', _heightCtrl,
                              decimal: true),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _metricField('Berat', 'kg', _weightCtrl,
                              decimal: true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Aktivitas Mingguan',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final level in ActivityLevel.values)
                          ChoiceChip(
                            label: Text(
                              level.label,
                              style: const TextStyle(fontSize: 12),
                            ),
                            selected: _activity == level,
                            backgroundColor: AppColors.card,
                            selectedColor: AppColors.softGreen,
                            side: BorderSide(
                              color: _activity == level
                                  ? AppColors.green
                                  : AppColors.line,
                            ),
                            onSelected: (_) =>
                                setState(() => _activity = level),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Fokus Perhitungan',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final p in const [
                          GoalPreset.deficit,
                          GoalPreset.maintenance,
                          GoalPreset.leanBulk,
                        ])
                          ChoiceChip(
                            label: Text(
                              p.label,
                              style: const TextStyle(fontSize: 12),
                            ),
                            selected: _calcPreset == p,
                            backgroundColor: AppColors.card,
                            selectedColor: AppColors.softGreen,
                            side: BorderSide(
                              color: _calcPreset == p
                                  ? AppColors.green
                                  : AppColors.line,
                            ),
                            onSelected: (_) =>
                                setState(() => _calcPreset = p),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _applyCalculator,
                      icon: const Icon(Icons.auto_fix_high_rounded),
                      label: const Text('Terapkan Hasil Perhitungan'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.darkGreen,
                        side: const BorderSide(color: AppColors.green),
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );

  Widget _metricField(
    String label,
    String suffix,
    TextEditingController controller, {
    required bool decimal,
  }) =>
      TextField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal),
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );

  Widget _sectionLabel(String text) => Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          color: AppColors.secondary,
          fontSize: 11,
          letterSpacing: 1,
        ),
      );

  String _fmtInt(int value) {
    final chars = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < chars.length; i++) {
      final posFromEnd = chars.length - i;
      buffer.write(chars[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) buffer.write('.');
    }
    return buffer.toString();
  }
}
