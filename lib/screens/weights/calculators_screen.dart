import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/glass_container.dart';
import '../../widgets/language_toggle_button.dart';

class CalculatorsScreen extends StatefulWidget {
  const CalculatorsScreen({super.key});

  @override
  State<CalculatorsScreen> createState() => _CalculatorsScreenState();
}

class _CalculatorsScreenState extends State<CalculatorsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  // 1RM state
  final TextEditingController _rmWeightCtrl =
      TextEditingController(text: '60');
  final TextEditingController _rmRepsCtrl = TextEditingController(text: '8');

  // Plate calculator state
  final TextEditingController _targetWeightCtrl =
      TextEditingController(text: '80');
  double _barWeight = 20;

  static const List<double> _availablePlates = [25, 20, 15, 10, 5, 2.5, 1.25];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _rmWeightCtrl.dispose();
    _rmRepsCtrl.dispose();
    _targetWeightCtrl.dispose();
    super.dispose();
  }

  double get _estimated1RM {
    final w = double.tryParse(_rmWeightCtrl.text.trim()) ?? 0;
    final r = int.tryParse(_rmRepsCtrl.text.trim()) ?? 0;
    if (w <= 0 || r <= 0) return 0;
    if (r == 1) return w;
    // Epley Formula
    return w * (1 + r / 30);
  }

  Map<double, int> get _platesPerSide {
    final target = double.tryParse(_targetWeightCtrl.text.trim()) ?? 0;
    double remaining = (target - _barWeight) / 2;
    final result = <double, int>{};
    if (remaining <= 0) return result;

    for (final p in _availablePlates) {
      final count = (remaining / p).floor();
      if (count > 0) {
        result[p] = count;
        remaining = ((remaining - (count * p)) * 100).round() / 100;
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'Gym Calculators', 'حاسبات الجيم')),
        actions: const [
          LanguageToggleButton(),
          SizedBox(width: 6),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: [
            Tab(text: tr(context, '1RM Calculator', 'أقصى وزن 1RM')),
            Tab(text: tr(context, 'Plate Calculator', 'حاسبة الطارات')),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _build1RMTab(),
          _buildPlateTab(),
        ],
      ),
    );
  }

  Widget _build1RMTab() {
    final oneRm = _estimated1RM;
    const percentages = [95, 90, 85, 80, 75, 70, 60];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AnimatedEntrance(
          index: 0,
          child: GlassContainer(
            padding: const EdgeInsets.all(22),
            tintColor: AppColors.primary,
            opacity: 0.1,
            borderColor: AppColors.primary.withValues(alpha: 0.4),
            child: Column(
              children: [
                Text(
                  tr(context, 'Estimated 1 Rep Max', 'أقصى وزن تقديري لعدة واحدة'),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${oneRm.toStringAsFixed(1)} kg',
                  style: const TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _rmWeightCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: tr(context, 'Weight (kg)', 'الوزن (كجم)'),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _rmRepsCtrl,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: tr(context, 'Reps', 'التكرارات'),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          tr(context, 'Training Percentages', 'نسب التمرين'),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 10),
        ...percentages.map((pct) {
          final val = oneRm * (pct / 100);
          return GlassContainer(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            borderRadius: 14,
            opacity: 0.06,
            boxShadow: const [],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$pct%',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.secondary,
                  ),
                ),
                Text(
                  '${val.toStringAsFixed(1)} kg',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPlateTab() {
    final plates = _platesPerSide;
    final target = double.tryParse(_targetWeightCtrl.text.trim()) ?? 0;
    final perSide = ((target - _barWeight) / 2).clamp(0.0, 500.0);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassContainer(
          padding: const EdgeInsets.all(20),
          tintColor: AppColors.secondary,
          opacity: 0.1,
          borderColor: AppColors.secondary.withValues(alpha: 0.4),
          child: Column(
            children: [
              Text(
                tr(context, 'Plates Per Side', 'الطارات لكل جنب'),
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${perSide.toStringAsFixed(perSide % 1 == 0 ? 0 : 2)} kg / side',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _targetWeightCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: tr(context, 'Target Total Weight (kg)', 'الوزن الإجمالي المطلوب (كجم)'),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          tr(context, 'Bar Weight', 'وزن البار'),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Row(
          children: [20.0, 15.0, 10.0].map((bw) {
            final selected = _barWeight == bw;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Center(child: Text('${bw.toInt()} kg')),
                  selected: selected,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.black : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => setState(() => _barWeight = bw),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        if (plates.isEmpty)
          Center(
            child: Text(
              tr(
                context,
                'No extra plates needed for this weight.',
                'مش محتاج طارات إضافية للوزن ده.',
              ),
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          )
        else
          ...plates.entries.map(
            (e) => GlassContainer(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              borderRadius: 16,
              opacity: 0.08,
              boxShadow: const [],
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${e.key.toStringAsFixed(e.key % 1 == 0 ? 0 : 2)} kg',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '× ${e.value} ${tr(context, 'per side', 'لكل جنب')}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
