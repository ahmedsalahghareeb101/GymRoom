import 'package:cloud_firestore/cloud_firestore.dart';

class WeightSetEntry {
  final double weightKg;
  final int reps;
  final bool isWarmup;

  const WeightSetEntry({
    required this.weightKg,
    required this.reps,
    this.isWarmup = false,
  });

  double get volume => isWarmup ? 0 : weightKg * reps;

  Map<String, dynamic> toMap() {
    return {
      'weightKg': weightKg,
      'reps': reps,
      'isWarmup': isWarmup,
    };
  }

  factory WeightSetEntry.fromMap(Map<String, dynamic> map) {
    return WeightSetEntry(
      weightKg: (map['weightKg'] as num?)?.toDouble() ?? 0,
      reps: (map['reps'] as num?)?.toInt() ?? 0,
      isWarmup: map['isWarmup'] == true,
    );
  }
}

class WeightLogModel {
  final String id;
  final String userId;
  final String? roomId;
  final String exerciseId;
  final String exerciseName;
  final String muscleGroup;
  final double maxWeightKg;
  final int totalSets;
  final double totalVolume;
  final List<WeightSetEntry> sets;
  final String notes;
  final DateTime loggedAt;

  const WeightLogModel({
    required this.id,
    required this.userId,
    this.roomId,
    required this.exerciseId,
    required this.exerciseName,
    required this.muscleGroup,
    required this.maxWeightKg,
    required this.totalSets,
    required this.totalVolume,
    required this.sets,
    this.notes = '',
    required this.loggedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'roomId': roomId ?? '',
      'exerciseId': exerciseId,
      'exerciseName': exerciseName,
      'muscleGroup': muscleGroup,
      'maxWeightKg': maxWeightKg,
      'totalSets': totalSets,
      'totalVolume': totalVolume,
      'sets': sets.map((s) => s.toMap()).toList(),
      'notes': notes,
      'loggedAt': Timestamp.fromDate(loggedAt),
    };
  }

  factory WeightLogModel.fromMap(String id, Map<String, dynamic> map) {
    final rawSets = map['sets'] as List? ?? [];
    final parsedSets = rawSets
        .whereType<Map>()
        .map((e) => WeightSetEntry.fromMap(Map<String, dynamic>.from(e)))
        .toList();

    DateTime date = DateTime.now();
    final rawDate = map['loggedAt'];
    if (rawDate is Timestamp) {
      date = rawDate.toDate();
    } else if (rawDate is DateTime) {
      date = rawDate;
    }

    return WeightLogModel(
      id: id,
      userId: map['userId']?.toString() ?? '',
      roomId: map['roomId']?.toString(),
      exerciseId: map['exerciseId']?.toString() ?? '',
      exerciseName: map['exerciseName']?.toString() ?? 'Exercise',
      muscleGroup: map['muscleGroup']?.toString() ?? 'General',
      maxWeightKg: (map['maxWeightKg'] as num?)?.toDouble() ?? 0,
      totalSets: (map['totalSets'] as num?)?.toInt() ?? parsedSets.length,
      totalVolume: (map['totalVolume'] as num?)?.toDouble() ?? 0,
      sets: parsedSets,
      notes: map['notes']?.toString() ?? '',
      loggedAt: date,
    );
  }
}
