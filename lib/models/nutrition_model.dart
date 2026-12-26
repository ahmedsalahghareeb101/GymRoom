import 'package:cloud_firestore/cloud_firestore.dart';

enum NutritionGoal {
  aggressiveCut,
  cut,
  maintain,
  leanBulk,
  bulk,
}

extension NutritionGoalX on NutritionGoal {
  String get labelEn {
    switch (this) {
      case NutritionGoal.aggressiveCut:
        return 'Aggressive Cut';
      case NutritionGoal.cut:
        return 'Cut (Fat Loss)';
      case NutritionGoal.maintain:
        return 'Maintain';
      case NutritionGoal.leanBulk:
        return 'Lean Bulk';
      case NutritionGoal.bulk:
        return 'Bulk (Muscle Gain)';
    }
  }

  String get labelAr {
    switch (this) {
      case NutritionGoal.aggressiveCut:
        return 'تنشيف سريع';
      case NutritionGoal.cut:
        return 'تنشيف (Cut)';
      case NutritionGoal.maintain:
        return 'ثبات وزن';
      case NutritionGoal.leanBulk:
        return 'ضخامة صافية (Lean Bulk)';
      case NutritionGoal.bulk:
        return 'ضخامة (Bulk)';
    }
  }

  int get calorieDelta {
    switch (this) {
      case NutritionGoal.aggressiveCut:
        return -700;
      case NutritionGoal.cut:
        return -450;
      case NutritionGoal.maintain:
        return 0;
      case NutritionGoal.leanBulk:
        return 250;
      case NutritionGoal.bulk:
        return 500;
    }
  }

  double get proteinPerKg {
    switch (this) {
      case NutritionGoal.aggressiveCut:
        return 2.2;
      case NutritionGoal.cut:
        return 2.0;
      case NutritionGoal.maintain:
        return 1.8;
      case NutritionGoal.leanBulk:
        return 1.8;
      case NutritionGoal.bulk:
        return 1.7;
    }
  }

  String get adviceAr {
    switch (this) {
      case NutritionGoal.aggressiveCut:
        return 'ركز على البروتين العالي والخضار للحفاظ على العضلات، وحاول تنام 8 ساعات.';
      case NutritionGoal.cut:
        return 'عجز سعرات متوازن يحرق الدهون مع الحفاظ على أوزانك في الجيم.';
      case NutritionGoal.maintain:
        return 'مناسب لتثبيت وزنك أو عمل Body Recomposition (بناء عضل وخسارة دهون معاً).';
      case NutritionGoal.leanBulk:
        return 'زيادة نظيفة بأقل نسبة دهون ممكنة. مثالي للاستمرار فترات طويلة.';
      case NutritionGoal.bulk:
        return 'فائض سعرات قوي لبناء حجم عضلي وقوة بسرعة مع تمرين شديد.';
    }
  }
}

class NutritionProfile {
  final String gender; // 'male' | 'female'
  final int age;
  final double heightCm;
  final double weightKg;
  final double activityMultiplier;
  final NutritionGoal goal;

  const NutritionProfile({
    this.gender = 'male',
    this.age = 21,
    this.heightCm = 175,
    this.weightKg = 75,
    this.activityMultiplier = 1.55,
    this.goal = NutritionGoal.leanBulk,
  });

  /// Mifflin-St Jeor equation
  double get bmr {
    final base = (10 * weightKg) + (6.25 * heightCm) - (5 * age);
    return gender == 'female' ? base - 161 : base + 5;
  }

  double get tdee => bmr * activityMultiplier;

  int get targetCalories {
    final raw = (tdee + goal.calorieDelta).round();
    return raw < 1200 ? 1200 : raw;
  }

  int get proteinGrams => (weightKg * goal.proteinPerKg).round();

  int get fatGrams => ((targetCalories * 0.25) / 9).round();

  int get carbGrams {
    final remainingCals =
        targetCalories - (proteinGrams * 4) - (fatGrams * 9);
    return (remainingCals / 4).clamp(50, 1000).round();
  }

  double get waterLiters => ((weightKg * 0.035) + 0.5);

  Map<String, dynamic> toMap() {
    return {
      'gender': gender,
      'age': age,
      'heightCm': heightCm,
      'weightKg': weightKg,
      'activityMultiplier': activityMultiplier,
      'goal': goal.name,
      'targetCalories': targetCalories,
      'proteinGrams': proteinGrams,
      'carbGrams': carbGrams,
      'fatGrams': fatGrams,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory NutritionProfile.fromMap(Map<String, dynamic> map) {
    final goalName = map['goal']?.toString() ?? 'leanBulk';
    final parsedGoal = NutritionGoal.values.firstWhere(
      (g) => g.name == goalName,
      orElse: () => NutritionGoal.leanBulk,
    );

    return NutritionProfile(
      gender: map['gender']?.toString() ?? 'male',
      age: (map['age'] as num?)?.toInt() ?? 21,
      heightCm: (map['heightCm'] as num?)?.toDouble() ?? 175,
      weightKg: (map['weightKg'] as num?)?.toDouble() ?? 75,
      activityMultiplier: (map['activityMultiplier'] as num?)?.toDouble() ?? 1.55,
      goal: parsedGoal,
    );
  }
}

class MealEntry {
  final String id;
  final String name;
  final String mealType; // Breakfast, Lunch, Dinner, Snack
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final DateTime createdAt;

  const MealEntry({
    required this.id,
    required this.name,
    required this.mealType,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'mealType': mealType,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory MealEntry.fromMap(String id, Map<String, dynamic> map) {
    DateTime date = DateTime.now();
    final raw = map['createdAt'];
    if (raw is Timestamp) date = raw.toDate();

    return MealEntry(
      id: id,
      name: map['name']?.toString() ?? 'Meal',
      mealType: map['mealType']?.toString() ?? 'Snack',
      calories: (map['calories'] as num?)?.toInt() ?? 0,
      protein: (map['protein'] as num?)?.toInt() ?? 0,
      carbs: (map['carbs'] as num?)?.toInt() ?? 0,
      fat: (map['fat'] as num?)?.toInt() ?? 0,
      createdAt: date,
    );
  }
}

class FoodSuggestion {
  final String nameAr;
  final String nameEn;
  final String serving;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final String category; // Bulk, Cut, High Protein

  const FoodSuggestion({
    required this.nameAr,
    required this.nameEn,
    required this.serving,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.category,
  });
}
