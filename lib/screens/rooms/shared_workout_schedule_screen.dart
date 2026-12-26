import 'package:flutter/material.dart';

import '../../data/curated_exercises.dart';
import '../../models/exercise_model.dart';
import '../../models/room_model.dart';
import '../../services/workout_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/exercise_image.dart';
import '../exercises/exercise_detail_screen.dart';
import '../weights/weight_tracker_screen.dart';

class SharedWorkoutScheduleScreen extends StatefulWidget {
  final RoomModel room;

  const SharedWorkoutScheduleScreen({
    super.key,
    required this.room,
  });

  @override
  State<SharedWorkoutScheduleScreen> createState() =>
      _SharedWorkoutScheduleScreenState();
}

class _SharedWorkoutScheduleScreenState
    extends State<SharedWorkoutScheduleScreen> {
  final WorkoutService _workoutService = WorkoutService();

  Map<String, dynamic>? _schedule;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final schedule =
          await _workoutService.getLatestApprovedSchedule(widget.room.roomId);

      if (!mounted) return;

      setState(() {
        _schedule = schedule;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  ExerciseModel _resolveExercise(Map raw) {
    final name = raw['name']?.toString() ?? 'Exercise';
    final curated = CuratedExercises.findByName(name);
    if (curated != null) return curated;
    return ExerciseModel.fromMap(Map<String, dynamic>.from(raw));
  }

  Widget _buildDay(Map day) {
    final dayName = day['dayName']?.toString() ?? 'Workout Day';
    final isRest = day['isRest'] == true;

    final muscles = day['muscleGroups'] is List
        ? day['muscleGroups'] as List
        : [];

    final exercises = day['exercises'] is List
        ? day['exercises'] as List
        : [];

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: ExpansionTile(
        shape: const Border(),
        initiallyExpanded: false,
        title: Text(
          dayName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          isRest
              ? 'Rest Day - Recovery'
              : '${muscles.length} muscle groups · ${exercises.length} exercises',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          if (muscles.isNotEmpty) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: muscles
                    .map((muscle) => Chip(label: Text(muscle.toString())))
                    .toList(),
              ),
            ),
            const Divider(height: 24),
          ],
          if (isRest)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text('يوم راحة واستشفاء عضلي. اشرب مياه ونام كويس!'),
            )
          else if (exercises.isEmpty)
            const Text('No exercises added.')
          else
            ...exercises.map((exercise) {
              if (exercise is! Map) return const SizedBox.shrink();
              final exModel = _resolveExercise(exercise);

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExerciseDetailScreen(
                        exercise: exModel,
                        roomId: widget.room.roomId,
                      ),
                    ),
                  ),
                  leading: ExerciseImage(
                    imageUrl: exModel.imageUrl,
                    muscleGroup: exModel.primaryMuscle,
                    width: 52,
                    height: 52,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  title: Text(
                    exModel.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    exModel.benchAngle ??
                        (exModel.arabicName.isNotEmpty
                            ? exModel.arabicName
                            : 'Tap for angles & form'),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 11.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.monitor_weight_outlined,
                      color: AppColors.secondary,
                      size: 20,
                    ),
                    tooltip: 'Log Weight',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => WeightTrackerScreen(
                          roomId: widget.room.roomId,
                          roomName: widget.room.roomName,
                          initialExerciseName: exModel.name,
                          initialMuscleGroup: exModel.primaryMuscle,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final days = _schedule?['days'] is List ? _schedule!['days'] as List : [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shared Squad Schedule'),
        actions: [
          IconButton(
            onPressed: _loadSchedule,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _loadSchedule,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : _schedule == null || days.isEmpty
                  ? const Center(
                      child: Text(
                        'No approved workout schedule yet.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadSchedule,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: days.length,
                        itemBuilder: (context, index) {
                          final day = days[index];
                          if (day is! Map) return const SizedBox.shrink();
                          return _buildDay(day);
                        },
                      ),
                    ),
    );
  }
}
