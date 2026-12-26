import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/nutrition_model.dart';

class NutritionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _profileRef(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('nutrition')
        .doc('profile');
  }

  CollectionReference<Map<String, dynamic>> _mealsRef(
    String userId,
    String dayKey,
  ) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('nutritionLogs')
        .doc(dayKey)
        .collection('meals');
  }

  static String todayKey([DateTime? date]) {
    final d = date ?? DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Future<NutritionProfile> getProfile(String userId) async {
    final doc = await _profileRef(userId).get();
    if (!doc.exists || doc.data() == null) {
      return const NutritionProfile();
    }
    return NutritionProfile.fromMap(doc.data()!);
  }

  Future<void> saveProfile({
    required String userId,
    required NutritionProfile profile,
  }) async {
    await _profileRef(userId).set(profile.toMap(), SetOptions(merge: true));
  }

  Stream<List<MealEntry>> watchTodayMeals(String userId) {
    return _mealsRef(userId, todayKey())
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => MealEntry.fromMap(doc.id, doc.data()))
            .toList());
  }

  Future<void> addMeal({
    required String userId,
    required String name,
    required String mealType,
    required int calories,
    required int protein,
    required int carbs,
    required int fat,
  }) async {
    await _mealsRef(userId, todayKey()).add({
      'name': name.trim(),
      'mealType': mealType,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteMeal({
    required String userId,
    required String mealId,
  }) async {
    await _mealsRef(userId, todayKey()).doc(mealId).delete();
  }
}
