import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/curated_exercises.dart';
import '../../l10n/app_strings.dart';
import '../../models/exercise_model.dart';
import '../../providers/locale_provider.dart';
import '../../services/exercise_api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/exercise_image.dart';
import '../../widgets/language_toggle_button.dart';
import 'exercise_detail_screen.dart';

class ExerciseLibraryScreen extends StatefulWidget {
  final String? roomId;

  const ExerciseLibraryScreen({
    super.key,
    this.roomId,
  });

  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  final ExerciseApiService _apiService = ExerciseApiService();
  final TextEditingController _searchController = TextEditingController();

  List<ExerciseModel> _allExercises = [...CuratedExercises.all];
  String _selectedMuscle = 'All';
  bool _onlyWithAngles = false;
  bool _loadingMore = true;

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  Future<void> _loadExercises() async {
    final results = await _apiService.getExercises();
    if (!mounted) return;
    setState(() {
      _allExercises = results;
      _loadingMore = false;
    });
  }

  List<ExerciseModel> get _filteredExercises {
    final query = _searchController.text.trim().toLowerCase();

    return _allExercises.where((ex) {
      if (_onlyWithAngles && !ex.isCurated) return false;

      if (_selectedMuscle != 'All') {
        final target = _selectedMuscle.toLowerCase();
        final matchesMuscle = ex.muscles.any((m) {
          final ml = m.toLowerCase();
          if (target == 'legs') {
            return ml.contains('leg') ||
                ml.contains('quad') ||
                ml.contains('glute') ||
                ml.contains('hamstring') ||
                ml.contains('calv') ||
                ml.contains('gastrocnemius') ||
                ml.contains('femoris');
          }
          if (target == 'chest') return ml.contains('chest') || ml.contains('pec');
          if (target == 'back') return ml.contains('back') || ml.contains('lat') || ml.contains('trapez');
          if (target == 'shoulders') return ml.contains('shoulder') || ml.contains('delt');
          if (target == 'biceps') return ml.contains('bicep');
          if (target == 'triceps') return ml.contains('tricep');
          if (target == 'abs') return ml.contains('ab') || ml.contains('oblique');
          return ml.contains(target);
        });
        if (!matchesMuscle) return false;
      }

      if (query.isNotEmpty) {
        final matchName = ex.name.toLowerCase().contains(query);
        final matchAr = ex.arabicName.toLowerCase().contains(query);
        final matchMuscle = ex.muscles.any((m) => m.toLowerCase().contains(query));
        final matchEquip = ex.equipment.any((e) => e.toLowerCase().contains(query));
        return matchName || matchAr || matchMuscle || matchEquip;
      }

      return true;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exercises = _filteredExercises;

    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'Exercises & Angles', 'التمارين والزوايا')),
        actions: [
          const LanguageToggleButton(),
          FilterChip(
            label: Text(tr(context, 'Guides Only', 'زوايا فقط')),
            selected: _onlyWithAngles,
            onSelected: (v) => setState(() => _onlyWithAngles = v),
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: tr(
                  context,
                  'Search exercises or equipment...',
                  'ابحث باسم التمرين أو الجهاز...',
                ),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close),
                      )
                    : null,
              ),
            ),
          ),

          // Muscle Category Chips
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: CuratedExercises.muscleCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final muscle = CuratedExercises.muscleCategories[index];
                final selected = muscle == _selectedMuscle;
                final isAr = context.watch<LocaleProvider>().isArabic;
                return ChoiceChip(
                  label: Text(
                    isAr ? CuratedExercises.muscleLabelAr(muscle) : muscle,
                  ),
                  selected: selected,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.black : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                  onSelected: (_) => setState(() => _selectedMuscle = muscle),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  tr(
                    context,
                    '${exercises.length} exercises',
                    '${exercises.length} تمارين متاحة',
                  ),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (_loadingMore)
                  const Row(
                    children: [
                      SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Loading more...',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: exercises.isEmpty
                ? const Center(
                    child: Text(
                      'No exercises match your search.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: exercises.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final ex = exercises[index];
                      return AnimatedEntrance(
                        index: index.clamp(0, 8),
                        child: _ExerciseCard(
                          exercise: ex,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ExerciseDetailScreen(
                                  exercise: ex,
                                  roomId: widget.roomId,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  final ExerciseModel exercise;
  final VoidCallback onTap;

  const _ExerciseCard({
    required this.exercise,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ScaleTapCard(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF191E2A), AppColors.surface],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Hero(
              tag: 'exercise_${exercise.id}_${exercise.name}',
              child: ExerciseImage(
                imageUrl: exercise.imageUrl,
                muscleGroup: exercise.primaryMuscle,
                width: 82,
                height: 82,
                borderRadius: BorderRadius.circular(14),
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (exercise.arabicName.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      exercise.arabicName,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 6),
                  if (exercise.benchAngle != null)
                    Row(
                      children: [
                        const Icon(
                          Icons.architecture,
                          size: 13,
                          color: AppColors.secondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            exercise.benchAngle!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      exercise.muscles.join(' • '),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (exercise.recommendedSetsReps != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${exercise.recommendedSetsReps} • ${exercise.equipment.join(', ')}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
