import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/weight_log_model.dart';

class WeightService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _logsRef(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('weightLogs');
  }

  Future<void> logWeight({
    required String userId,
    String? roomId,
    required String exerciseId,
    required String exerciseName,
    required String muscleGroup,
    required List<WeightSetEntry> sets,
    String notes = '',
  }) async {
    double maxWeight = 0;
    double totalVolume = 0;

    for (final s in sets) {
      if (!s.isWarmup && s.weightKg > maxWeight) {
        maxWeight = s.weightKg;
      }
      totalVolume += s.volume;
    }

    final log = WeightLogModel(
      id: '',
      userId: userId,
      roomId: roomId,
      exerciseId: exerciseId,
      exerciseName: exerciseName,
      muscleGroup: muscleGroup,
      maxWeightKg: maxWeight,
      totalSets: sets.length,
      totalVolume: totalVolume,
      sets: sets,
      notes: notes.trim(),
      loggedAt: DateTime.now(),
    );

    await _logsRef(userId).add(log.toMap());
  }

  Stream<List<WeightLogModel>> watchUserLogs(String userId) {
    return _logsRef(userId)
        .orderBy('loggedAt', descending: true)
        .limit(200)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => WeightLogModel.fromMap(doc.id, doc.data()))
            .toList());
  }

  Future<List<WeightLogModel>> getLogsForExercise({
    required String userId,
    required String exerciseName,
  }) async {
    final snap = await _logsRef(userId)
        .orderBy('loggedAt', descending: true)
        .limit(100)
        .get();

    final lower = exerciseName.trim().toLowerCase();
    return snap.docs
        .map((doc) => WeightLogModel.fromMap(doc.id, doc.data()))
        .where((log) => log.exerciseName.trim().toLowerCase() == lower)
        .toList();
  }

  Future<void> deleteLog({
    required String userId,
    required String logId,
  }) async {
    await _logsRef(userId).doc(logId).delete();
  }

  /// Groups logs by exercise name to quickly show each exercise's
  /// LAST weight and all-time PR (Personal Record).
  Map<String, ExerciseWeightSummary> summarizeByExercise(
    List<WeightLogModel> logs,
  ) {
    final map = <String, ExerciseWeightSummary>{};

    for (final log in logs) {
      final key = log.exerciseName.trim();
      final existing = map[key];
      if (existing == null) {
        map[key] = ExerciseWeightSummary(
          exerciseName: key,
          muscleGroup: log.muscleGroup,
          lastWeightKg: log.maxWeightKg,
          prWeightKg: log.maxWeightKg,
          lastLoggedAt: log.loggedAt,
          sessionsCount: 1,
          history: [log],
        );
      } else {
        final isNewer = log.loggedAt.isAfter(existing.lastLoggedAt);
        map[key] = ExerciseWeightSummary(
          exerciseName: key,
          muscleGroup: existing.muscleGroup,
          lastWeightKg: isNewer ? log.maxWeightKg : existing.lastWeightKg,
          prWeightKg: log.maxWeightKg > existing.prWeightKg
              ? log.maxWeightKg
              : existing.prWeightKg,
          lastLoggedAt: isNewer ? log.loggedAt : existing.lastLoggedAt,
          sessionsCount: existing.sessionsCount + 1,
          history: [...existing.history, log],
        );
      }
    }

    return map;
  }
}

class ExerciseWeightSummary {
  final String exerciseName;
  final String muscleGroup;
  final double lastWeightKg;
  final double prWeightKg;
  final DateTime lastLoggedAt;
  final int sessionsCount;
  final List<WeightLogModel> history;

  const ExerciseWeightSummary({
    required this.exerciseName,
    required this.muscleGroup,
    required this.lastWeightKg,
    required this.prWeightKg,
    required this.lastLoggedAt,
    required this.sessionsCount,
    required this.history,
  });
}
