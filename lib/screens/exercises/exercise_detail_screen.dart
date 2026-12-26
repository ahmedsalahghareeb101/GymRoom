import 'package:flutter/material.dart';

import '../../data/curated_exercises.dart';
import '../../models/exercise_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/exercise_image.dart';
import '../weights/weight_tracker_screen.dart';

class ExerciseDetailScreen extends StatefulWidget {
  final ExerciseModel exercise;
  final String? roomId;

  const ExerciseDetailScreen({
    super.key,
    required this.exercise,
    this.roomId,
  });

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  int _selectedImageIndex = 0;

  List<String> get _images {
    final list = <String>[];
    if (widget.exercise.imageUrl != null &&
        widget.exercise.imageUrl!.isNotEmpty) {
      list.add(widget.exercise.imageUrl!);
    }
    for (final img in widget.exercise.galleryImages) {
      if (img.isNotEmpty && !list.contains(img)) {
        list.add(img);
      }
    }
    return list;
  }

  Widget _buildAngleBadge({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ex = widget.exercise;
    final images = _images;
    final currentImage =
        images.isNotEmpty ? images[_selectedImageIndex] : ex.imageUrl;

    return Scaffold(
      appBar: AppBar(
        title: Text(ex.name),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          // Main Exercise Image
          Hero(
            tag: 'exercise_${ex.id}_${ex.name}',
            child: Container(
              height: 240,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: ExerciseImage(
                imageUrl: currentImage,
                muscleGroup: ex.primaryMuscle,
                width: double.infinity,
                height: 240,
                borderRadius: BorderRadius.circular(22),
                fit: BoxFit.contain,
              ),
            ),
          ),

          if (images.length > 1) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 62,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: images.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final selected = idx == _selectedImageIndex;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedImageIndex = idx),
                    child: Container(
                      width: 68,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? AppColors.primary
                              : AppColors.border,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: ExerciseImage(
                        imageUrl: images[idx],
                        muscleGroup: ex.primaryMuscle,
                        borderRadius: BorderRadius.circular(10),
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          const SizedBox(height: 18),

          // Titles & Arabic helper name
          Text(
            ex.name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          if (ex.arabicName.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              ex.arabicName,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
          const SizedBox(height: 12),

          // Tags
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...ex.muscles.map((m) => Chip(
                    label: Text('$m (${CuratedExercises.muscleLabelAr(m)})'),
                    avatar: const Icon(Icons.bolt, size: 15, color: AppColors.primary),
                  )),
              if (ex.recommendedSetsReps != null)
                Chip(
                  label: Text(ex.recommendedSetsReps!),
                  avatar: const Icon(Icons.repeat, size: 15, color: AppColors.secondary),
                ),
              if (ex.difficulty != null)
                Chip(
                  label: Text(ex.difficulty!),
                  avatar: const Icon(Icons.trending_up, size: 15, color: AppColors.accentOrange),
                ),
            ],
          ),

          if (ex.equipment.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Equipment: ${ex.equipment.join(', ')}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],

          const SizedBox(height: 18),

          // Angles & Setup Section
          if (ex.benchAngle != null || ex.grip != null || ex.targetPart != null) ...[
            const Text(
              'زوايا التمرين والأداء | Angles & Setup',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            if (ex.benchAngle != null) ...[
              _buildAngleBadge(
                icon: Icons.architecture,
                label: 'زاوية الدكة / البكرة (Bench / Cable Angle)',
                value: ex.benchAngle!,
                color: AppColors.primary,
              ),
              const SizedBox(height: 10),
            ],
            if (ex.grip != null) ...[
              _buildAngleBadge(
                icon: Icons.pan_tool_outlined,
                label: 'نوع القبضة (Grip)',
                value: ex.grip!,
                color: AppColors.secondary,
              ),
              const SizedBox(height: 10),
            ],
            if (ex.targetPart != null) ...[
              _buildAngleBadge(
                icon: Icons.gps_fixed,
                label: 'الجزء المستهدف (Target Area)',
                value: ex.targetPart!,
                color: AppColors.accentOrange,
              ),
              const SizedBox(height: 10),
            ],
          ],

          // Description
          if (ex.cleanDescription.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Overview',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ex.cleanDescription,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Form Tips
          if (ex.formTips.isNotEmpty) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.success.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.check_circle, color: AppColors.success, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'نصائح الأداء الصح (Form Tips)',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...ex.formTips.map(
                    (tip) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ', style: TextStyle(color: AppColors.success, fontSize: 16)),
                          Expanded(
                            child: Text(
                              tip,
                              textDirection: TextDirection.rtl,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Common Mistakes
          if (ex.commonMistakes.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.danger.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: AppColors.danger, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'أخطاء شائعة تجنبها (Common Mistakes)',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...ex.commonMistakes.map(
                    (m) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('✕ ', style: TextStyle(color: AppColors.danger, fontSize: 14)),
                          Expanded(
                            child: Text(
                              m,
                              textDirection: TextDirection.rtl,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => WeightTrackerScreen(
                roomId: widget.roomId,
                initialExerciseName: ex.name,
                initialMuscleGroup: ex.primaryMuscle,
              ),
            ),
          );
        },
        icon: const Icon(Icons.monitor_weight_outlined),
        label: const Text('Log Weight | سجل وزنك'),
      ),
    );
  }
}
