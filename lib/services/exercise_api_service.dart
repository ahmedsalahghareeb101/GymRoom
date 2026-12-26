import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/curated_exercises.dart';
import '../models/exercise_model.dart';

class ExerciseApiService {
  static const String _baseUrl = 'https://wger.de/api/v2/exerciseinfo/';
  static List<ExerciseModel>? _cachedAll;

  /// Fetches curated exercises immediately, enriched with live wger.de exercises
  /// (including images when available). Falls back cleanly to curated exercises if offline.
  Future<List<ExerciseModel>> getExercises({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedAll != null && _cachedAll!.isNotEmpty) {
      return _cachedAll!;
    }

    final merged = <ExerciseModel>[...CuratedExercises.all];
    final seenNames = merged.map((e) => e.name.toLowerCase()).toSet();

    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'limit': '100',
        'language': '2',
      },
    );

    try {
      final response = await http
          .get(
            uri,
            headers: const {
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final results = (data is Map<String, dynamic>) ? data['results'] : null;

        if (results is List) {
          for (final item in results.whereType<Map<String, dynamic>>()) {
            final ex = ExerciseModel.fromJson(item);
            if (ex.id != 0 &&
                ex.name != 'Unnamed Exercise' &&
                !seenNames.contains(ex.name.toLowerCase())) {
              seenNames.add(ex.name.toLowerCase());
              merged.add(ex);
            }
          }
        }
      }
    } catch (_) {
      // Offline or API timeout: keep curated library so UX never breaks.
    }

    _cachedAll = merged;
    return merged;
  }
}
