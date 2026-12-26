
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/exercise_model.dart';
import '../../services/exercise_api_service.dart';
import '../../services/workout_service.dart';

class _PersonalDayDraft {
  final String name;
  bool isRest;

  final Set<String> muscleGroups = {};
  final Set<int> exerciseIds = {};

  final Map<int, Map<String, dynamic>> savedExerciseData = {};

  _PersonalDayDraft(
    this.name, {
    this.isRest = false,
  });
}

class CreatePersonalWorkoutScreen extends StatefulWidget {
  final String roomId;
  final String roomName;

  const CreatePersonalWorkoutScreen({
    super.key,
    required this.roomId,
    required this.roomName,
  });

  @override
  State<CreatePersonalWorkoutScreen> createState() =>
      _CreatePersonalWorkoutScreenState();
}

class _CreatePersonalWorkoutScreenState
    extends State<CreatePersonalWorkoutScreen> {
  final WorkoutService _workoutService = WorkoutService();

  List<ExerciseModel> _exercises = [];
  final List<_PersonalDayDraft> _days = [];

  final List<String> _dayOptions =
      List.generate(7, (index) => 'Day ${index + 1}');

  String _selectedDay = 'Day 1';

  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('Please login first');
      }

      final exercises = await ExerciseApiService().getExercises();

      final savedDays = await _workoutService.getPersonalWorkout(
        roomId: widget.roomId,
        userId: user.uid,
      );

      _days.clear();

      for (final savedDay in savedDays) {
        final savedName =
            savedDay['dayName']?.toString() ?? 'Day 1';

        final isRest = savedDay['isRest'] == true ||
            savedName.toLowerCase().startsWith('rest');

        String dayName = savedName;

        if (isRest && !_dayOptions.contains(dayName)) {
          final remaining = _dayOptions
              .where(
                (name) => !_days.any((day) => day.name == name),
              )
              .toList();

          if (remaining.isEmpty) continue;

          dayName = remaining.first;
        }

        if (!_dayOptions.contains(dayName) ||
            _days.any((day) => day.name == dayName)) {
          continue;
        }

        final day = _PersonalDayDraft(
          dayName,
          isRest: isRest,
        );

        final muscles = savedDay['muscleGroups'];

        if (muscles is List && !isRest) {
          day.muscleGroups.addAll(
            muscles.map((e) => e.toString()),
          );
        }

        final ids = savedDay['exerciseIds'];

        if (ids is List && !isRest) {
          for (final id in ids) {
            final parsedId = int.tryParse(id.toString());

            if (parsedId != null) {
              day.exerciseIds.add(parsedId);
            }
          }
        }

        final savedExercises = savedDay['exercises'];

        if (savedExercises is List && !isRest) {
          for (final item in savedExercises) {
            if (item is Map) {
              final exerciseData =
                  Map<String, dynamic>.from(item);

              final id = int.tryParse(
                exerciseData['id'].toString(),
              );

              if (id != null) {
                day.savedExerciseData[id] = exerciseData;
              }
            }
          }
        }

        _days.add(day);
      }

      if (!mounted) return;

      final remainingDays = _dayOptions
          .where(
            (name) => !_days.any((day) => day.name == name),
          )
          .toList();

      setState(() {
        _exercises = exercises;

        if (remainingDays.isNotEmpty) {
          _selectedDay = remainingDays.first;
        }

        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  void _addDay(String dayName) {
    if (_days.any((day) => day.name == dayName)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This day already exists'),
        ),
      );
      return;
    }

    setState(() {
      _days.add(_PersonalDayDraft(dayName));
    });
  }

  void _toggleRest(_PersonalDayDraft day, bool value) {
    setState(() {
      day.isRest = value;

      if (value) {
        day.muscleGroups.clear();
        day.exerciseIds.clear();
      }
    });
  }

  void _removeDay(_PersonalDayDraft day) {
    setState(() {
      _days.remove(day);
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

  List<ExerciseModel> _getDayExercises(
    _PersonalDayDraft day,
  ) {
    if (day.isRest || day.muscleGroups.isEmpty) {
      return [];
    }

    return _exercises.where((exercise) {
      return exercise.muscles.any(
        (muscle) => day.muscleGroups.contains(muscle),
      );
    }).toList();
  }

  Future<void> _savePersonalWorkout() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login first'),
        ),
      );
      return;
    }

    if (_days.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add at least one workout day'),
        ),
      );
      return;
    }

    for (final day in _days) {
      if (day.isRest) continue;

      if (day.muscleGroups.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Select muscles for ${day.name}'),
          ),
        );
        return;
      }

      if (day.exerciseIds.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Select exercises for ${day.name}'),
          ),
        );
        return;
      }
    }

    setState(() {
      _saving = true;
    });

    try {
      final daysData = _days.map((day) {
        if (day.isRest) {
          return <String, dynamic>{
            'dayName': day.name,
            'isRest': true,
            'muscleGroups': <String>[],
            'exerciseIds': <int>[],
            'exercises': <Map<String, dynamic>>[],
          };
        }

        final exerciseData = <Map<String, dynamic>>[];

        for (final id in day.exerciseIds) {
          final currentExercise = _exercises.where(
            (exercise) => exercise.id == id,
          );

          if (currentExercise.isNotEmpty) {
            final exercise = currentExercise.first;

            exerciseData.add(exercise.toMap());
          } else if (day.savedExerciseData.containsKey(id)) {
            exerciseData.add(
              day.savedExerciseData[id]!,
            );
          }
        }

        return <String, dynamic>{
          'dayName': day.name,
          'isRest': false,
          'muscleGroups': day.muscleGroups.toList(),
          'exerciseIds': day.exerciseIds.toList(),
          'exercises': exerciseData,
        };
      }).toList();

      await _workoutService.savePersonalWorkout(
        roomId: widget.roomId,
        userId: user.uid,
        days: daysData,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Personal workout saved successfully'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save workout: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal Workout'),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Failed to load workout please check your network',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _loadData,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : _buildWorkoutBuilder(),
    );
  }

  Widget _buildWorkoutBuilder() {
    final availableDays = _dayOptions
        .where(
          (name) => !_days.any((day) => day.name == name),
        )
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Personal workout for ${widget.roomName}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Select Workout Day',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 360) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildDayDropdown(availableDays),
                        const SizedBox(height: 8),
                        _buildAddDayButton(availableDays),
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(
                        child: _buildDayDropdown(availableDays),
                      ),
                      const SizedBox(width: 10),
                      _buildAddDayButton(availableDays),
                    ],
                  );
                },
              ),
              const SizedBox(height: 8),
              Text(
                'Exercises loaded: ${_exercises.length}',
                style: const TextStyle(
                  color: Colors.grey,
                ),
              ),
              const Text(
                'Hold and drag days to change their order',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _days.isEmpty
              ? const Center(
                  child: Text(
                    'No workout days yet. Select a day to add it.',
                  ),
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _days.length,
                  onReorder: _reorderDays,
                  itemBuilder: (context, index) {
                    final day = _days[index];

                    return Container(
                      key: ValueKey(day.name),
                      child: _buildDayCard(day),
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
                onPressed: _saving ? null : _savePersonalWorkout,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Save Personal Workout'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDayDropdown(List<String> availableDays) {
    return DropdownButtonFormField<String>(
      initialValue: availableDays.isEmpty ? null : _selectedDay,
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
    );
  }

  Widget _buildAddDayButton(List<String> availableDays) {
    return ElevatedButton(
      onPressed: availableDays.isEmpty
          ? null
          : () {
              _addDay(_selectedDay);

              final remainingDays = _dayOptions
                  .where(
                    (name) => !_days.any((day) => day.name == name),
                  )
                  .toList();

              if (remainingDays.isNotEmpty) {
                setState(() {
                  _selectedDay = remainingDays.first;
                });
              }
            },
      child: const Text('Add Day'),
    );
  }

  Widget _buildDayCard(_PersonalDayDraft day) {
    final muscleGroups = _exercises
        .expand((exercise) => exercise.muscles)
        .toSet()
        .toList()
      ..sort();

    final filteredExercises = _getDayExercises(day);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(
          day.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          day.isRest
              ? 'Rest day - Recovery'
              : '${day.muscleGroups.length} muscle groups • '
                  '${day.exerciseIds.length} exercises',
        ),
        children: [
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
            ),
            secondary: const Icon(Icons.hotel),
            title: const Text(
              'Rest',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: const Text('No exercises for this day'),
            value: day.isRest,
            onChanged: (value) => _toggleRest(day, value),
          ),
          if (day.isRest)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'This day is set as a rest day. No muscle groups or exercises are needed.',
                textAlign: TextAlign.center,
              ),
            )
          else ...[
            const Padding(
              padding: EdgeInsets.all(12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Select Muscle Groups',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: muscleGroups.map((muscle) {
                  return FilterChip(
                    label: Text(muscle),
                    selected: day.muscleGroups.contains(muscle),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          day.muscleGroups.add(muscle);
                        } else {
                          day.muscleGroups.remove(muscle);

                          final stillSelected = _getDayExercises(day)
                              .map((exercise) => exercise.id)
                              .toSet();

                          day.exerciseIds.removeWhere(
                            (id) => !stillSelected.contains(id),
                          );
                        }
                      });
                    },
                  );
                }).toList(),
              ),
            ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.all(12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Select Exercises',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            if (day.muscleGroups.isEmpty)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Select a muscle group first'),
              )
            else if (filteredExercises.isEmpty)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'No exercises found for these muscle groups',
                ),
              )
            else
              ...filteredExercises.map((exercise) {
                return CheckboxListTile(
                  title: Text(
                    exercise.name,
                    softWrap: true,
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.description,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                        softWrap: true,
                      ),
                      if (exercise.equipment.isNotEmpty)
                        Text(
                          'Equipment: ${exercise.equipment}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                          softWrap: true,
                        ),
                    ],
                  ),
                  value: day.exerciseIds.contains(exercise.id),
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
          TextButton.icon(
            onPressed: () => _removeDay(day),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Remove Day'),
          ),
        ],
      ),
    );
  }
}
