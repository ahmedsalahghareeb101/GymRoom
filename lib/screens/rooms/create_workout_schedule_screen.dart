
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/exercise_model.dart';
import '../../models/room_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/exercise_api_service.dart';
import '../../services/workout_service.dart';

class _WorkoutDayDraft {
  final String name;
  bool isRest;
  final Set<String> muscleGroups = {};
  final Set<int> exerciseIds = {};

  _WorkoutDayDraft(this.name, {this.isRest = false});
}

class CreateWorkoutScheduleScreen extends StatefulWidget {
  final RoomModel room;

  const CreateWorkoutScheduleScreen({
    super.key,
    required this.room,
  });

  @override
  State<CreateWorkoutScheduleScreen> createState() =>
      _CreateWorkoutScheduleScreenState();
}

class _CreateWorkoutScheduleScreenState
    extends State<CreateWorkoutScheduleScreen> {
  final ExerciseApiService _apiService = ExerciseApiService();
  final WorkoutService _workoutService = WorkoutService();

  final List<String> _dayOptions =
      List.generate(7, (index) => 'Day ${index + 1}');

  String _selectedDay = 'Day 1';

  List<ExerciseModel> _exercises = [];
  List<String> _availableMuscles = [];
  final List<_WorkoutDayDraft> _days = [];

  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final exercises = await _apiService.getExercises();

      final muscles = exercises
          .expand((exercise) => exercise.muscles)
          .where((muscle) => muscle.isNotEmpty)
          .toSet()
          .toList()
        ..sort();

      final schedule = await _workoutService
          .getLatestApprovedSchedule(widget.room.roomId);

      if (!mounted) return;

      _days.clear();
      _exercises = exercises;
      _availableMuscles = muscles;

      if (schedule != null) {
        final savedDays = schedule['days'];

        if (savedDays is List) {
          for (final savedDay in savedDays) {
            if (savedDay is! Map) continue;

            final name = savedDay['dayName']?.toString() ?? '';
            final isRest = savedDay['isRest'] == true ||
                name.toLowerCase().startsWith('rest');

            if (name.isEmpty) continue;

            String dayName = name;

            // Convert previously saved standalone Rest days
            // into an available Day entry.
            if (isRest && !_dayOptions.contains(dayName)) {
              final remaining = _dayOptions
                  .where((day) =>
                      !_days.any((item) => item.name == day))
                  .toList();

              if (remaining.isEmpty) continue;
              dayName = remaining.first;
            }

            if (!_dayOptions.contains(dayName) ||
                _days.any((day) => day.name == dayName)) {
              continue;
            }

            final draft = _WorkoutDayDraft(
              dayName,
              isRest: isRest,
            );

            final savedMuscles = savedDay['muscleGroups'];
            if (savedMuscles is List && !isRest) {
              draft.muscleGroups.addAll(
                savedMuscles.map((item) => item.toString()),
              );
            }

            final savedIds = savedDay['exerciseIds'];
            if (savedIds is List && !isRest) {
              for (final id in savedIds) {
                if (id is num) {
                  draft.exerciseIds.add(id.toInt());
                }
              }
            }

            _days.add(draft);
          }
        }
      }

      final remainingDays = _dayOptions
          .where((day) => !_days.any((item) => item.name == day))
          .toList();

      setState(() {
        if (remainingDays.isNotEmpty) {
          _selectedDay = remainingDays.first;
        }
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = "Couldn't load please check your network";
        _isLoading = false;
      });
    }
  }

  void _addDay() {
    if (_days.any((day) => day.name == _selectedDay)) {
      _showMessage('$_selectedDay already exists.');
      return;
    }

    setState(() {
      _days.add(_WorkoutDayDraft(_selectedDay));

      final remainingDays = _dayOptions
          .where((day) => !_days.any((item) => item.name == day))
          .toList();

      if (remainingDays.isNotEmpty) {
        _selectedDay = remainingDays.first;
      }
    });
  }

  void _toggleRest(_WorkoutDayDraft day, bool value) {
    setState(() {
      day.isRest = value;

      if (value) {
        day.muscleGroups.clear();
        day.exerciseIds.clear();
      }
    });
  }

  void _reorderDays(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex--;
      }

      final day = _days.removeAt(oldIndex);
      _days.insert(newIndex, day);
    });
  }

  List<ExerciseModel> _getExercisesForDay(
    _WorkoutDayDraft day,
  ) {
    if (day.isRest || day.muscleGroups.isEmpty) return [];

    return _exercises.where((exercise) {
      return exercise.muscles.any(
        (muscle) => day.muscleGroups.contains(muscle),
      );
    }).toList();
  }

  Future<void> _saveSchedule() async {
    if (_days.isEmpty) {
      _showMessage('Please add at least one workout day.');
      return;
    }

    for (final day in _days) {
      if (day.isRest) continue;

      if (day.muscleGroups.isEmpty) {
        _showMessage('Choose muscle groups for ${day.name}.');
        return;
      }

      if (day.exerciseIds.isEmpty) {
        _showMessage('Choose at least one exercise for ${day.name}.');
        return;
      }
    }

    final user = context.read<AuthProvider>().user;

    if (user == null) {
      _showMessage('Please login again.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final daysData = _days.map((day) {
        if (day.isRest) {
          return {
            'dayName': day.name,
            'isRest': true,
            'muscleGroups': <String>[],
            'exerciseIds': <int>[],
            'exercises': <Map<String, dynamic>>[],
          };
        }

        return {
          'dayName': day.name,
          'isRest': false,
          'muscleGroups': day.muscleGroups.toList(),
          'exerciseIds': day.exerciseIds.toList(),
          'exercises': _exercises
              .where(
                (exercise) => day.exerciseIds.contains(exercise.id),
              )
              .map((exercise) => exercise.toMap())
              .toList(),
        };
      }).toList();

      final isAdmin =
          await _workoutService.submitSharedWorkoutProposal(
        roomId: widget.room.roomId,
        createdBy: user.uid,
        days: daysData,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isAdmin
                ? 'Workout schedule approved successfully!'
                : 'Workout proposal submitted. Waiting for admin approval.',
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _showMessage('Could not save workout: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildDayCard(_WorkoutDayDraft day, int index) {
    final dayExercises = _getExercisesForDay(day);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: ExpansionTile(
        initiallyExpanded: index == 0,
        title: Text(
          day.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          day.isRest
              ? 'Rest Day - Recovery'
              : '${day.muscleGroups.length} muscle groups · '
                  '${day.exerciseIds.length} exercises',
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.hotel),
            title: const Text(
              'Rest',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: const Text('No exercises for this day'),
            value: day.isRest,
            onChanged: (value) => _toggleRest(day, value),
          ),
          if (day.isRest)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'This day is set as a rest day. No muscle groups or exercises are needed.',
                textAlign: TextAlign.center,
              ),
            )
          else ...[
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Choose Muscle Groups',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _availableMuscles.map((muscle) {
                final selected = day.muscleGroups.contains(muscle);

                return FilterChip(
                  label: Text(muscle),
                  selected: selected,
                  onSelected: (value) {
                    setState(() {
                      if (value) {
                        day.muscleGroups.add(muscle);
                      } else {
                        day.muscleGroups.remove(muscle);

                        final stillUsed = _exercises
                            .where(
                              (exercise) => exercise.muscles.any(
                                (item) =>
                                    day.muscleGroups.contains(item),
                              ),
                            )
                            .map((exercise) => exercise.id)
                            .toSet();

                        day.exerciseIds.removeWhere(
                          (id) => !stillUsed.contains(id),
                        );
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const Divider(height: 28),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Choose Exercises',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            if (day.muscleGroups.isEmpty)
              const Text('Choose muscle groups first.')
            else if (dayExercises.isEmpty)
              const Text('No exercises found for these muscle groups.')
            else
              ...dayExercises.map((exercise) {
                return CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  value: day.exerciseIds.contains(exercise.id),
                  title: Text(exercise.name),
                  subtitle: Text(
                    exercise.equipment.isEmpty
                        ? 'Equipment: Not specified'
                        : 'Equipment: ${exercise.equipment.join(', ')}',
                  ),
                  onChanged: (selected) {
                    setState(() {
                      if (selected == true) {
                        day.exerciseIds.add(exercise.id);
                      } else {
                        day.exerciseIds.remove(exercise.id);
                      }
                    });
                  },
                );
              }),
          ],
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                setState(() {
                  _days.remove(day);
                });
              },
              icon: const Icon(Icons.delete_outline),
              label: const Text('Remove Day'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final availableDays = _dayOptions
        .where((day) => !_days.any((item) => item.name == day))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Workout Schedule'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off, size: 45),
                        const SizedBox(height: 12),
                        const Text(
                          'Could not load workout data.',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _loadData,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Select Workout Day',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: availableDays.isEmpty
                                      ? null
                                      : _selectedDay,
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                  ),
                                  hint: const Text('Select a day'),
                                  items: availableDays.map((day) {
                                    return DropdownMenuItem<String>(
                                      value: day,
                                      child: Text(day),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    if (value == null) return;
                                    setState(() {
                                      _selectedDay = value;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                onPressed: availableDays.isEmpty
                                    ? null
                                    : _addDay,
                                child: const Text('Add Day'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${_exercises.length} exercises loaded',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                            ),
                          ),
                          if (_days.isNotEmpty)
                            const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                'Hold and drag days to change their order.',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: _days.isEmpty
                          ? const Center(
                              child: Text(
                                'No workout days yet.\n'
                                'Select a day to add it.',
                                textAlign: TextAlign.center,
                              ),
                            )
                          : ReorderableListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _days.length,
                              onReorder: _reorderDays,
                              itemBuilder: (context, index) {
                                final day = _days[index];

                                return Container(
                                  key: ValueKey(day.name),
                                  child: _buildDayCard(day, index),
                                );
                              },
                            ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed:
                                _isSaving ? null : _saveSchedule,
                            child: _isSaving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Submit Schedule'),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
