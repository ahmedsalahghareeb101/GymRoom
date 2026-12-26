import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ExerciseImage extends StatelessWidget {
  final String? imageUrl;
  final String muscleGroup;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final BoxFit fit;

  const ExerciseImage({
    super.key,
    required this.imageUrl,
    required this.muscleGroup,
    this.width,
    this.height,
    this.borderRadius,
    this.fit = BoxFit.cover,
  });

  Color _accentForMuscle(String muscle) {
    final m = muscle.toLowerCase();
    if (m.contains('chest') || m.contains('pec')) return AppColors.accentOrange;
    if (m.contains('back') || m.contains('lat')) return AppColors.secondary;
    if (m.contains('shoulder') || m.contains('delt')) return AppColors.accentPurple;
    if (m.contains('leg') || m.contains('quad') || m.contains('glute')) {
      return AppColors.primary;
    }
    if (m.contains('bicep') || m.contains('tricep') || m.contains('arm')) {
      return AppColors.accentPink;
    }
    return AppColors.primary;
  }

  IconData _iconForMuscle(String muscle) {
    final m = muscle.toLowerCase();
    if (m.contains('leg') || m.contains('quad') || m.contains('glute')) {
      return Icons.directions_run;
    }
    if (m.contains('abs') || m.contains('core')) {
      return Icons.bolt;
    }
    return Icons.fitness_center;
  }

  Widget _buildFallback() {
    final accent = _accentForMuscle(muscleGroup);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accent.withValues(alpha: 0.24),
            AppColors.surfaceElevated,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _iconForMuscle(muscleGroup),
              color: accent,
              size: (height != null && height! < 90) ? 26 : 42,
            ),
            if (height == null || height! >= 95) ...[
              const SizedBox(height: 6),
              Text(
                muscleGroup,
                style: TextStyle(
                  color: accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(14);
    final url = imageUrl?.trim();

    return ClipRRect(
      borderRadius: radius,
      child: Container(
        width: width,
        height: height,
        color: AppColors.surfaceElevated,
        child: (url != null && url.isNotEmpty)
            ? Image.network(
                url,
                width: width,
                height: height,
                fit: fit,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return _buildFallback();
                },
                errorBuilder: (context, error, stackTrace) {
                  return _buildFallback();
                },
              )
            : _buildFallback(),
      ),
    );
  }
}
