import '../models/nutrition_model.dart';

class FoodDatabase {
  static const List<FoodSuggestion> foods = [
    FoodSuggestion(
      nameAr: 'صدور دجاج مشوية',
      nameEn: 'Grilled Chicken Breast',
      serving: '150g cooked',
      calories: 248,
      protein: 46,
      carbs: 0,
      fat: 5,
      category: 'High Protein',
    ),
    FoodSuggestion(
      nameAr: 'بيض مسلوق (3 بيضات)',
      nameEn: '3 Boiled Eggs',
      serving: '3 large',
      calories: 215,
      protein: 19,
      carbs: 1,
      fat: 14,
      category: 'High Protein',
    ),
    FoodSuggestion(
      nameAr: 'جبنة قريش خفيفة',
      nameEn: 'Cottage Cheese (Quraish)',
      serving: '150g',
      calories: 145,
      protein: 21,
      carbs: 5,
      fat: 4,
      category: 'Cut',
    ),
    FoodSuggestion(
      nameAr: 'أرز أبيض مطبوخ',
      nameEn: 'Cooked White Rice',
      serving: '200g',
      calories: 260,
      protein: 5,
      carbs: 56,
      fat: 1,
      category: 'Bulk',
    ),
    FoodSuggestion(
      nameAr: 'شوفان باللبن وموزة',
      nameEn: 'Oats + Milk + Banana',
      serving: '80g oats + 250ml milk',
      calories: 520,
      protein: 19,
      carbs: 84,
      fat: 11,
      category: 'Bulk',
    ),
    FoodSuggestion(
      nameAr: 'تونة في ماء (مصفاة)',
      nameEn: 'Canned Tuna in Water',
      serving: '1 can (140g)',
      calories: 165,
      protein: 36,
      carbs: 0,
      fat: 2,
      category: 'Cut',
    ),
    FoodSuggestion(
      nameAr: 'بطاطا حلوة مشوية',
      nameEn: 'Baked Sweet Potato',
      serving: '200g',
      calories: 180,
      protein: 4,
      carbs: 41,
      fat: 0,
      category: 'Bulk',
    ),
    FoodSuggestion(
      nameAr: 'فول بالزيت والليمون',
      nameEn: 'Fava Beans (Ful)',
      serving: '1 bowl (200g)',
      calories: 250,
      protein: 14,
      carbs: 34,
      fat: 6,
      category: 'High Protein',
    ),
    FoodSuggestion(
      nameAr: 'زبادي يوناني سادة',
      nameEn: 'Plain Greek Yogurt',
      serving: '170g',
      calories: 130,
      protein: 17,
      carbs: 7,
      fat: 3,
      category: 'Cut',
    ),
    FoodSuggestion(
      nameAr: 'زبدة فول سوداني + توست',
      nameEn: 'Peanut Butter Toast',
      serving: '2 tbsp + 2 slices',
      calories: 360,
      protein: 13,
      carbs: 34,
      fat: 19,
      category: 'Bulk',
    ),
    FoodSuggestion(
      nameAr: 'لحم بقري قليل الدهن',
      nameEn: 'Lean Beef Steak',
      serving: '150g cooked',
      calories: 300,
      protein: 40,
      carbs: 0,
      fat: 15,
      category: 'High Protein',
    ),
    FoodSuggestion(
      nameAr: 'سكوب واي بروتين',
      nameEn: 'Whey Protein Scoop',
      serving: '1 scoop (30g)',
      calories: 120,
      protein: 24,
      carbs: 3,
      fat: 2,
      category: 'High Protein',
    ),
  ];

  static Map<String, List<String>> getMealPlan(NutritionGoal goal) {
    final isBulk =
        goal == NutritionGoal.bulk || goal == NutritionGoal.leanBulk;
    final isCut =
        goal == NutritionGoal.cut || goal == NutritionGoal.aggressiveCut;

    if (isBulk) {
      return {
        'الفطار (Breakfast)': [
          '80–100 جم شوفان + لبن + موزة + ملعقة زبدة فول سوداني',
          '3 بيضات مسلوقة أو أومليت + رغيف عيش بلدي',
        ],
        'الغداء (Lunch)': [
          '200 جم صدور فراخ أو لحمة حمراء',
          '250–300 جم أرز أبيض أو مكرونة + سلطة',
        ],
        'قبل التمرين (Pre-Workout)': [
          'موزة + قهوة سادة أو 2 توست بمربى قبل التمرين بـ 45 دقيقة',
        ],
        'بعد التمرين / العشاء (Post/Dinner)': [
          '150 جم فراخ أو علبة تونة + بطاطا حلوة أو أرز',
          'قبل النوم: 150 جم جبنة قريش أو زبادي يوناني',
        ],
      };
    }

    if (isCut) {
      return {
        'الفطار (Breakfast)': [
          '3 بياض بيض + بيضة كاملة + خيار وطماطم',
          'رغيف سن أو 40 جم شوفان بالماء',
        ],
        'الغداء (Lunch)': [
          '200 جم صدور دجاج مشوية أو سمك مشوي',
          '120–150 جم أرز مسلوق أو بطاطا + طبق سلطة كبير',
        ],
        'سناك (Snack)': [
          'تفاحة أو خيار + كوب زبادي يوناني أو سكوب واي بروتين',
        ],
        'العشاء (Dinner)': [
          'علبة تونة في ماء مصفاة أو 150 جم جبنة قريش بزيت زيتون خفيف',
        ],
      };
    }

    return {
      'الفطار (Breakfast)': [
        '3 بيضات + 2 توست أسمر + خضار',
      ],
      'الغداء (Lunch)': [
        '180 جم صدور دجاج أو لحم قليل الدهن + 200 جم أرز + سلطة',
      ],
      'سناك (Snack)': [
        'زبادي يوناني + حفنة مكسرات أو موزة',
      ],
      'العشاء (Dinner)': [
        'جبنة قريش أو تونة + سلطة خضراء',
      ],
    };
  }
}
