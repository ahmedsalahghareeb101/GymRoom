import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../data/curated_exercises.dart';
import '../../models/exercise_model.dart';
import '../../services/workout_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/exercise_image.dart';
import '../exercises/exercise_detail_screen.dart';
import '../weights/weight_tracker_screen.dart';
import 'create_personal_workout_screen.dart';

class PersonalWorkoutScreen extends StatefulWidget {
  final String roomId;
  final String roomName;

  const PersonalWorkoutScreen({
    super.key,
    required this.roomId,
    required this.roomName,
  });

  @override
  State<PersonalWorkoutScreen> createState() => _PersonalWorkoutScreenState();
}

class _PersonalWorkoutScreenState extends State<PersonalWorkoutScreen> {
  final WorkoutService _workoutService = WorkoutService();

  List<Map<String, dynamic>> _days = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadWorkout();
  }

  Future<void> _loadWorkout() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() {
        _loading = false;
        _error = 'Please login first';
      });
      return;
    }

    try {
      final days = await _workoutService.getPersonalWorkout(
        roomId: widget.roomId,
        userId: user.uid,
      );

      if (!mounted) return;

      setState(() {
        _days = days;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = "Couldn't load please check your network";
      });
    }
  }

  Future<void> _openBuilder() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CreatePersonalWorkoutScreen(
          roomId: widget.roomId,
          roomName: widget.roomName,
        ),
      ),
    );

    if (result == true) {
      setState(() => _loading = true);
      await _loadWorkout();
    }
  }

  Future<void> _deleteWorkout() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Personal Workout'),
        content: const Text(
          'Are you sure you want to delete your personal workout?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _workoutService.deletePersonalWorkout(
        roomId: widget.roomId,
        userId: user.uid,
      );

      if (!mounted) return;

      setState(() => _days = []);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Personal workout deleted')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete workout: $e')),
      );
    }
  }

  ExerciseModel _resolveExercise(Map<String, dynamic> raw) {
    final name = raw['name']?.toString() ?? 'Exercise';
    final curated = CuratedExercises.findByName(name);
    if (curated != null) return curated;
    return ExerciseModel.fromMap(raw);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal Workout'),
        actions: [
          if (_days.isNotEmpty)
            IconButton(
              onPressed: _deleteWorkout,
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete workout',
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            setState(() => _loading = true);
                            _loadWorkout();
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : _days.isEmpty
                  ? const Center(
                      child: Text(
                        'No personal workout yet.\nTap Edit to build yours!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
                      itemCount: _days.length,
                      itemBuilder: (context, index) =>
                          _buildDayCard(_days[index]),
                    ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openBuilder,
        icon: const Icon(Icons.edit),
        label: Text(
          _days.isEmpty ? 'Create Workout' : 'Edit Workout',
        ),
      ),
    );
  }

  Widget _buildDayCard(Map<String, dynamic> day) {
    final dayName = day['dayName']?.toString() ?? 'Workout Day';
    final isRest = day['isRest'] == true;

    final muscles = (day['muscleGroups'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    final exercises = (day['exercises'] as List?)
            ?.whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList() ??
        [];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        shape: const Border(),
        initiallyExpanded: true,
        title: Text(
          dayName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          isRest
              ? 'Rest Day - Recovery'
              : '${muscles.length} muscle groups • ${exercises.length} exercises',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
        children: [
          if (muscles.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: muscles.map((m) => Chip(label: Text(m))).toList(),
                ),
              ),
            ),
          if (isRest)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text('يوم راحة واستشفاء عضلي.'),
            )
          else
            ...exercises.map((exercise) {
              final exModel = _resolveExercise(exercise);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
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
                        roomId: widget.roomId,
                      ),
                    ),
                  ),
                  leading: ExerciseImage(
                    imageUrl: exModel.imageUrl,
                    muscleGroup: exModel.primaryMuscle,
                    width: 50,
                    height: 50,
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
                            : 'Tap for image & angles'),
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
                          roomId: widget.roomId,
                          roomName: widget.roomName,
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
}
