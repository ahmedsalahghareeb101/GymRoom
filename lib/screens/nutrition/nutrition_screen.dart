import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/food_database.dart';
import '../../l10n/app_strings.dart';
import '../../models/nutrition_model.dart';
import '../../providers/locale_provider.dart';
import '../../services/nutrition_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/language_toggle_button.dart';

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen>
    with SingleTickerProviderStateMixin {
  final NutritionService _nutritionService = NutritionService();
  late final TabController _tabController;

  NutritionProfile _profile = const NutritionProfile();
  final TextEditingController _ageCtrl = TextEditingController(text: '21');
  final TextEditingController _heightCtrl = TextEditingController(text: '175');
  final TextEditingController _weightCtrl = TextEditingController(text: '75');
  bool _savingProfile = false;
  bool _loading = true;

  static const List<Map<String, dynamic>> _activityLevels = [
    {'label': 'قليل الحركة (Sedentary)', 'value': 1.2},
    {'label': 'خفيف (1–3 أيام/أسبوع)', 'value': 1.375},
    {'label': 'متوسط (3–5 أيام/أسبوع)', 'value': 1.55},
    {'label': 'عالي (6–7 أيام/أسبوع)', 'value': 1.725},
    {'label': 'رياضي محترف (2x/يوم)', 'value': 1.9},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _loading = false);
      return;
    }

    try {
      final p = await _nutritionService.getProfile(user.uid);
      if (!mounted) return;
      setState(() {
        _profile = p;
        _ageCtrl.text = p.age.toString();
        _heightCtrl.text = p.heightCm.toStringAsFixed(0);
        _weightCtrl.text = p.weightKg.toStringAsFixed(0);
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _recalculate() {
    final age = int.tryParse(_ageCtrl.text.trim()) ?? _profile.age;
    final height = double.tryParse(_heightCtrl.text.trim()) ?? _profile.heightCm;
    final weight = double.tryParse(_weightCtrl.text.trim()) ?? _profile.weightKg;

    setState(() {
      _profile = NutritionProfile(
        gender: _profile.gender,
        age: age.clamp(12, 99),
        heightCm: height.clamp(120, 230),
        weightKg: weight.clamp(35, 220),
        activityMultiplier: _profile.activityMultiplier,
        goal: _profile.goal,
      );
    });
  }

  Future<void> _saveProfile() async {
    _recalculate();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _savingProfile = true);
    try {
      await _nutritionService.saveProfile(userId: user.uid, profile: _profile);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Saved! Target: ${_profile.targetCalories} kcal (${_profile.goal.labelAr})',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save plan: $e')),
      );
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  Future<void> _showAddMealDialog({FoodSuggestion? prefill}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final nameCtrl = TextEditingController(text: prefill?.nameAr ?? '');
    final calCtrl =
        TextEditingController(text: prefill?.calories.toString() ?? '');
    final proCtrl =
        TextEditingController(text: prefill?.protein.toString() ?? '');
    final carbCtrl =
        TextEditingController(text: prefill?.carbs.toString() ?? '');
    final fatCtrl = TextEditingController(text: prefill?.fat.toString() ?? '');
    String mealType = 'Lunch';

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Meal | إضافة وجبة'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Meal Name'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: mealType,
                  items: ['Breakfast', 'Lunch', 'Dinner', 'Snack']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => mealType = v);
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: calCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Calories'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: proCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Protein g'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: carbCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Carbs g'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: fatCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Fat g'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && nameCtrl.text.trim().isNotEmpty) {
      await _nutritionService.addMeal(
        userId: user.uid,
        name: nameCtrl.text.trim(),
        mealType: mealType,
        calories: int.tryParse(calCtrl.text.trim()) ?? 0,
        protein: int.tryParse(proCtrl.text.trim()) ?? 0,
        carbs: int.tryParse(carbCtrl.text.trim()) ?? 0,
        fat: int.tryParse(fatCtrl.text.trim()) ?? 0,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added "${nameCtrl.text.trim()}"')),
        );
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'Nutrition & Calories', 'التغذية والسعرات')),
        actions: const [LanguageToggleButton()],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: [
            Tab(text: tr(context, 'Calculator', 'الحاسبة')),
            Tab(text: tr(context, 'Today', 'يومي')),
            Tab(text: tr(context, 'Meal Plan', 'النظام')),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildCalculatorTab(),
                user == null
                    ? const Center(child: Text('Please login first'))
                    : _buildTodayTab(user.uid),
                _buildMealPlanTab(),
              ],
            ),
    );
  }

  Widget _buildCalculatorTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Live Result Hero Card
        AnimatedEntrance(
          index: 0,
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A2634), Color(0xFF111722)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.45),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
          child: Column(
            children: [
              Text(
                context.watch<LocaleProvider>().isArabic
                    ? _profile.goal.labelAr
                    : _profile.goal.labelEn,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${_profile.targetCalories}',
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                tr(context, 'Target kcal / day', 'سعرة حرارية يومياً'),
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _MacroPill(
                    label: 'Protein',
                    value: '${_profile.proteinGrams}g',
                    color: AppColors.accentOrange,
                  ),
                  _MacroPill(
                    label: 'Carbs',
                    value: '${_profile.carbGrams}g',
                    color: AppColors.secondary,
                  ),
                  _MacroPill(
                    label: 'Fat',
                    value: '${_profile.fatGrams}g',
                    color: AppColors.accentPurple,
                  ),
                  _MacroPill(
                    label: 'Water',
                    value: '${_profile.waterLiters.toStringAsFixed(1)}L',
                    color: AppColors.primary,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                _profile.goal.adviceAr,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ),
          ),
        ),

        const SizedBox(height: 20),

        // Goal Selector (Bulk / Cut / Maintain)
        Text(
          tr(context, 'Choose Your Goal', 'اختر هدفك'),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: NutritionGoal.values.map((goal) {
            final selected = goal == _profile.goal;
            final isAr = context.watch<LocaleProvider>().isArabic;
            return ChoiceChip(
              label: Text(isAr ? goal.labelAr : goal.labelEn),
              selected: selected,
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: selected ? Colors.black : AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
              onSelected: (_) {
                setState(() {
                  _profile = NutritionProfile(
                    gender: _profile.gender,
                    age: _profile.age,
                    heightCm: _profile.heightCm,
                    weightKg: _profile.weightKg,
                    activityMultiplier: _profile.activityMultiplier,
                    goal: goal,
                  );
                });
              },
            );
          }).toList(),
        ),

        const SizedBox(height: 20),

        // Gender
        Text(
          tr(context, 'Gender', 'النوع'),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: Center(child: Text(tr(context, 'Male', 'ذكر'))),
                selected: _profile.gender == 'male',
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: _profile.gender == 'male'
                      ? Colors.black
                      : AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
                onSelected: (_) {
                  setState(() {
                    _profile = NutritionProfile(
                      gender: 'male',
                      age: _profile.age,
                      heightCm: _profile.heightCm,
                      weightKg: _profile.weightKg,
                      activityMultiplier: _profile.activityMultiplier,
                      goal: _profile.goal,
                    );
                  });
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ChoiceChip(
                label: Center(child: Text(tr(context, 'Female', 'أنثى'))),
                selected: _profile.gender == 'female',
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: _profile.gender == 'female'
                      ? Colors.black
                      : AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
                onSelected: (_) {
                  setState(() {
                    _profile = NutritionProfile(
                      gender: 'female',
                      age: _profile.age,
                      heightCm: _profile.heightCm,
                      weightKg: _profile.weightKg,
                      activityMultiplier: _profile.activityMultiplier,
                      goal: _profile.goal,
                    );
                  });
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Measurements
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _weightCtrl,
                keyboardType: TextInputType.number,
                onChanged: (_) => _recalculate(),
                decoration: const InputDecoration(labelText: 'Weight (kg)'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _heightCtrl,
                keyboardType: TextInputType.number,
                onChanged: (_) => _recalculate(),
                decoration: const InputDecoration(labelText: 'Height (cm)'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _ageCtrl,
                keyboardType: TextInputType.number,
                onChanged: (_) => _recalculate(),
                decoration: const InputDecoration(labelText: 'Age'),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        Text(
          tr(context, 'Activity Level', 'مستوى النشاط'),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<double>(
          initialValue: _activityLevels
                  .any((a) => a['value'] == _profile.activityMultiplier)
              ? _profile.activityMultiplier
              : 1.55,
          items: _activityLevels
              .map((item) => DropdownMenuItem<double>(
                    value: item['value'] as double,
                    child: Text(item['label'] as String),
                  ))
              .toList(),
          onChanged: (v) {
            if (v == null) return;
            setState(() {
              _profile = NutritionProfile(
                gender: _profile.gender,
                age: _profile.age,
                heightCm: _profile.heightCm,
                weightKg: _profile.weightKg,
                activityMultiplier: v,
                goal: _profile.goal,
              );
            });
          },
        ),

        const SizedBox(height: 22),

        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: _savingProfile ? null : _saveProfile,
            icon: _savingProfile
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.black,
                    ),
                  )
                : const Icon(Icons.save),
            label: Text(
              _savingProfile
                  ? tr(context, 'Saving...', 'جاري الحفظ...')
                  : tr(context, 'Save Nutrition Plan', 'حفظ خطتي الغذائية'),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            'BMR: ${_profile.bmr.round()} kcal  •  Maintenance (TDEE): ${_profile.tdee.round()} kcal',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildTodayTab(String userId) {
    return StreamBuilder<List<MealEntry>>(
      stream: _nutritionService.watchTodayMeals(userId),
      builder: (context, snapshot) {
        final meals = snapshot.data ?? [];
        final totalCal = meals.fold<int>(0, (s, m) => s + m.calories);
        final totalPro = meals.fold<int>(0, (s, m) => s + m.protein);
        final totalCarb = meals.fold<int>(0, (s, m) => s + m.carbs);
        final totalFat = meals.fold<int>(0, (s, m) => s + m.fat);
        final remaining = _profile.targetCalories - totalCal;
        final calProgress =
            (totalCal / _profile.targetCalories).clamp(0.0, 1.0);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$totalCal / ${_profile.targetCalories} kcal',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        remaining >= 0
                            ? 'متبقي $remaining'
                            : 'زيادة ${remaining.abs()}',
                        style: TextStyle(
                          color: remaining >= 0
                              ? AppColors.primary
                              : AppColors.danger,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: calProgress,
                      minHeight: 10,
                      backgroundColor: AppColors.surfaceElevated,
                      color: remaining >= 0
                          ? AppColors.primary
                          : AppColors.danger,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _ProgressRow(
                    label: 'Protein',
                    current: totalPro,
                    target: _profile.proteinGrams,
                    color: AppColors.accentOrange,
                  ),
                  const SizedBox(height: 8),
                  _ProgressRow(
                    label: 'Carbs',
                    current: totalCarb,
                    target: _profile.carbGrams,
                    color: AppColors.secondary,
                  ),
                  const SizedBox(height: 8),
                  _ProgressRow(
                    label: 'Fat',
                    current: totalFat,
                    target: _profile.fatGrams,
                    color: AppColors.accentPurple,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: () => _showAddMealDialog(),
              icon: const Icon(Icons.add),
              label: const Text('Add Custom Meal | إضافة وجبة'),
            ),
            const SizedBox(height: 18),
            const Text(
              'Today\'s Meals | وجبات اليوم',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const SizedBox(height: 8),
            if (meals.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Text(
                  'لسه ما أضفتش وجبات النهاردة. اضغط Add Custom Meal أو اختار من النظام الغذائي!',
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              )
            else
              ...meals.map(
                (m) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.surfaceElevated,
                      child: Icon(Icons.restaurant,
                          color: AppColors.primary, size: 18),
                    ),
                    title: Text(m.name),
                    subtitle: Text(
                      '${m.mealType} • P:${m.protein}g  C:${m.carbs}g  F:${m.fat}g',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${m.calories} kcal',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              size: 18, color: AppColors.danger),
                          onPressed: () => _nutritionService.deleteMeal(
                            userId: userId,
                            mealId: m.id,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildMealPlanTab() {
    final plan = FoodDatabase.getMealPlan(_profile.goal);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              const Icon(Icons.auto_awesome, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'خطة مقترحة لهدفك: ${_profile.goal.labelAr} (${_profile.targetCalories} سعرة)',
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...plan.entries.map(
          (entry) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.key,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 8),
                ...entry.value.map(
                  (line) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• $line',
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'أكلات جيم سريعة الإضافة (Quick Add Foods)',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 10),
        ...FoodDatabase.foods.map(
          (food) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(food.nameAr),
              subtitle: Text(
                '${food.serving} • ${food.calories} kcal • P:${food.protein}g C:${food.carbs}g F:${food.fat}g',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              trailing: IconButton.filledTonal(
                icon: const Icon(Icons.add, size: 18),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.16),
                  foregroundColor: AppColors.primary,
                ),
                onPressed: () => _showAddMealDialog(prefill: food),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MacroPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MacroPill({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _ProgressRow extends StatelessWidget {
  final String label;
  final int current;
  final int target;
  final Color color;

  const _ProgressRow({
    required this.label,
    required this.current,
    required this.target,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final safeTarget = target <= 0 ? 1 : target;
    final p = (current / safeTarget).clamp(0.0, 1.0);
    return Row(
      children: [
        SizedBox(
          width: 58,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: p,
              minHeight: 7,
              backgroundColor: AppColors.surfaceElevated,
              color: color,
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 68,
          child: Text(
            '${current}g/${target}g',
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
