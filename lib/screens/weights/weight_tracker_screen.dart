import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../data/curated_exercises.dart';
import '../../l10n/app_strings.dart';
import '../../models/weight_log_model.dart';
import '../../services/weight_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/language_toggle_button.dart';
import 'calculators_screen.dart';

class WeightTrackerScreen extends StatefulWidget {
  final String? roomId;
  final String? roomName;
  final String? initialExerciseName;
  final String? initialMuscleGroup;

  const WeightTrackerScreen({
    super.key,
    this.roomId,
    this.roomName,
    this.initialExerciseName,
    this.initialMuscleGroup,
  });

  @override
  State<WeightTrackerScreen> createState() => _WeightTrackerScreenState();
}

class _WeightTrackerScreenState extends State<WeightTrackerScreen>
    with SingleTickerProviderStateMixin {
  final WeightService _weightService = WeightService();
  late final TabController _tabController;

  // Logger state
  final TextEditingController _exerciseController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  String _muscleGroup = 'Chest';
  final List<_SetDraft> _sets = [
    _SetDraft(weight: '20', reps: '10'),
    _SetDraft(weight: '20', reps: '10'),
    _SetDraft(weight: '20', reps: '10'),
  ];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final openLogTab = widget.initialExerciseName != null &&
        widget.initialExerciseName!.isNotEmpty;
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: openLogTab ? 1 : 0,
    );

    if (openLogTab) {
      _exerciseController.text = widget.initialExerciseName!;
      _muscleGroup = widget.initialMuscleGroup ?? 'Chest';
    } else {
      _exerciseController.text = CuratedExercises.all.first.name;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _exerciseController.dispose();
    _notesController.dispose();
    for (final s in _sets) {
      s.dispose();
    }
    super.dispose();
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  Future<void> _saveLog() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first')),
      );
      return;
    }

    final name = _exerciseController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter an exercise name')),
      );
      return;
    }

    final entries = <WeightSetEntry>[];
    for (final s in _sets) {
      final w = double.tryParse(s.weightCtrl.text.trim()) ?? 0;
      final r = int.tryParse(s.repsCtrl.text.trim()) ?? 0;
      if (w > 0 && r > 0) {
        entries.add(WeightSetEntry(
          weightKg: w,
          reps: r,
          isWarmup: s.isWarmup,
        ));
      }
    }

    if (entries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one set with weight & reps')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await _weightService.logWeight(
        userId: user.uid,
        roomId: widget.roomId,
        exerciseId: name.toLowerCase().replaceAll(' ', '_'),
        exerciseName: name,
        muscleGroup: _muscleGroup,
        sets: entries,
        notes: _notesController.text,
      );

      // Optional share to squad chat
      if (!mounted) return;
      _notesController.clear();
      _tabController.animateTo(0);

      final maxW = entries
          .where((e) => !e.isWarmup)
          .fold<double>(0, (prev, e) => e.weightKg > prev ? e.weightKg : prev);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved $name — ${maxW.toStringAsFixed(maxW % 1 == 0 ? 0 : 1)} kg!'),
          action: (widget.roomId != null && widget.roomId!.isNotEmpty)
              ? SnackBarAction(
                  label: 'Share PR',
                  textColor: AppColors.primary,
                  onPressed: () => _shareToRoomChat(name, maxW, entries.length),
                )
              : null,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save weight: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _shareToRoomChat(
    String exerciseName,
    double maxWeight,
    int setsCount,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || widget.roomId == null) return;

    final senderName = user.displayName?.trim().isNotEmpty == true
        ? user.displayName!.trim()
        : user.email?.split('@').first ?? 'GymRoom User';

    final wText = maxWeight.toStringAsFixed(maxWeight % 1 == 0 ? 0 : 1);

    await FirebaseFirestore.instance
        .collection('rooms')
        .doc(widget.roomId)
        .collection('messages')
        .add({
      'senderId': user.uid,
      'senderName': senderName,
      'senderPhotoUrl': user.photoURL ?? '',
      'text': '💪 Logged $exerciseName: $wText kg × $setsCount sets!',
      'type': 'pr',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  void _openRestTimer() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _RestTimerSheet(),
    );
  }

  void _pickExerciseDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'اختر التمرين | Choose Exercise',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: CuratedExercises.all.length,
                    itemBuilder: (context, i) {
                      final ex = CuratedExercises.all[i];
                      return ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppColors.surfaceElevated,
                          child: Icon(Icons.fitness_center,
                              color: AppColors.primary, size: 18),
                        ),
                        title: Text(ex.name),
                        subtitle: Text(
                          ex.arabicName,
                          style: const TextStyle(color: AppColors.textSecondary),
                        ),
                        trailing: Text(
                          ex.primaryMuscle,
                          style: const TextStyle(
                            color: AppColors.secondary,
                            fontSize: 12,
                          ),
                        ),
                        onTap: () {
                          setState(() {
                            _exerciseController.text = ex.name;
                            _muscleGroup = ex.primaryMuscle;
                          });
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'My Weights & PRs', 'أوزاني وأرقامي القياسية')),
        actions: [
          const LanguageToggleButton(),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CalculatorsScreen()),
            ),
            icon: const Icon(Icons.calculate_outlined),
            tooltip: tr(context, '1RM & Plate Calculator', 'حاسبة 1RM والطارات'),
          ),
          IconButton(
            onPressed: _openRestTimer,
            icon: const Icon(Icons.timer_outlined),
            tooltip: tr(context, 'Rest Timer', 'مؤقت الراحة'),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: [
            Tab(
              icon: const Icon(Icons.history),
              text: tr(context, 'History', 'أوزاني'),
            ),
            Tab(
              icon: const Icon(Icons.add_circle_outline),
              text: tr(context, 'Log', 'تسجيل وزن'),
            ),
          ],
        ),
      ),
      body: user == null
          ? const Center(child: Text('Please login first.'))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildHistoryTab(user.uid),
                _buildLogTab(),
              ],
            ),
    );
  }

  Widget _buildHistoryTab(String userId) {
    return StreamBuilder<List<WeightLogModel>>(
      stream: _weightService.watchUserLogs(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final logs = snapshot.data ?? [];
        if (logs.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.monitor_weight_outlined,
                    size: 64,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    tr(
                      context,
                      'No weights logged yet',
                      'لسه مسجلتش أوزانك!',
                    ),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr(
                      context,
                      'Log your weights here so you always remember your last lift and personal records (PRs).',
                      'سجل أوزان كل تمرين هنا عشان متنساش شلت كام المرة اللي فاتت وتشوف أرقامك القياسية.',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => _tabController.animateTo(1),
                    icon: const Icon(Icons.add),
                    label: Text(tr(context, 'Log First Workout', 'سجل أول تمرين')),
                  ),
                ],
              ),
            ),
          );
        }

        final summaries = _weightService.summarizeByExercise(logs).values.toList()
          ..sort((a, b) => b.lastLoggedAt.compareTo(a.lastLoggedAt));

        final allTimeBest = summaries.fold<double>(
          0,
          (prev, s) => s.prWeightKg > prev ? s.prWeightKg : prev,
        );

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Summary header banner
            AnimatedEntrance(
              index: 0,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _MiniStat(
                      value: '${summaries.length}',
                      label: 'Exercises',
                      color: AppColors.primary,
                    ),
                    _MiniStat(
                      value: '${logs.length}',
                      label: 'Sessions',
                      color: AppColors.secondary,
                    ),
                    _MiniStat(
                      value: '${allTimeBest.toStringAsFixed(0)} kg',
                      label: 'Top Lift',
                      color: AppColors.accentOrange,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              tr(
                context,
                'Last Weights & Personal Records',
                'آخر أوزانك وأعلى رقم قياسي',
              ),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            ...summaries.map((summary) {
              final lastText = summary.lastWeightKg
                  .toStringAsFixed(summary.lastWeightKg % 1 == 0 ? 0 : 1);
              final prText = summary.prWeightKg
                  .toStringAsFixed(summary.prWeightKg % 1 == 0 ? 0 : 1);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: ExpansionTile(
                  shape: const Border(),
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.16),
                    child: const Icon(
                      Icons.fitness_center,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    summary.exerciseName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        _WeightBadge(
                          label: 'Last: $lastText kg',
                          color: AppColors.secondary,
                        ),
                        _WeightBadge(
                          label: 'PR: $prText kg',
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_circle, color: AppColors.primary),
                    tooltip: 'Log again',
                    onPressed: () {
                      setState(() {
                        _exerciseController.text = summary.exerciseName;
                        _muscleGroup = summary.muscleGroup;
                        for (final s in _sets) {
                          s.weightCtrl.text = lastText;
                        }
                      });
                      _tabController.animateTo(1);
                    },
                  ),
                  children: summary.history.map((log) {
                    return ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 2,
                      ),
                      title: Text(
                        log.sets
                            .map((s) =>
                                '${s.weightKg.toStringAsFixed(s.weightKg % 1 == 0 ? 0 : 1)}kg×${s.reps}${s.isWarmup ? ' (W)' : ''}')
                            .join('  •  '),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        '${_formatDate(log.loggedAt)} • Vol: ${log.totalVolume.toStringAsFixed(0)} kg${log.notes.isNotEmpty ? ' • ${log.notes}' : ''}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline,
                            size: 18, color: AppColors.danger),
                        onPressed: () => _weightService.deleteLog(
                          userId: userId,
                          logId: log.id,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildLogTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Exercise selector
        Text(
          tr(context, 'Exercise', 'التمرين'),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _exerciseController,
                decoration: const InputDecoration(
                  hintText: 'اسم التمرين (e.g. Bench Press)',
                  prefixIcon: Icon(Icons.fitness_center),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              onPressed: _pickExerciseDialog,
              icon: const Icon(Icons.list_alt),
              tooltip: 'Pick from library',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surfaceElevated,
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.all(14),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Muscle group dropdown
        Text(
          tr(context, 'Muscle Group', 'العضلة'),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: CuratedExercises.muscleCategories
                  .where((m) => m != 'All')
                  .contains(_muscleGroup)
              ? _muscleGroup
              : 'Chest',
          items: CuratedExercises.muscleCategories
              .where((m) => m != 'All')
              .map((m) => DropdownMenuItem(
                    value: m,
                    child: Text('$m (${CuratedExercises.muscleLabelAr(m)})'),
                  ))
              .toList(),
          onChanged: (v) {
            if (v != null) setState(() => _muscleGroup = v);
          },
        ),

        const SizedBox(height: 20),

        // Sets header
        Row(
          children: [
            Text(
              tr(context, 'Sets & Weights', 'المجموعات والأوزان'),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () {
                final lastW =
                    _sets.isNotEmpty ? _sets.last.weightCtrl.text : '20';
                final lastR =
                    _sets.isNotEmpty ? _sets.last.repsCtrl.text : '10';
                setState(() {
                  _sets.add(_SetDraft(weight: lastW, reps: lastR));
                });
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Set'),
            ),
          ],
        ),

        ...List.generate(_sets.length, (i) {
          final s = _sets[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: s.isWarmup
                    ? AppColors.warning.withValues(alpha: 0.4)
                    : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => s.isWarmup = !s.isWarmup),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: s.isWarmup
                          ? AppColors.warning.withValues(alpha: 0.2)
                          : AppColors.primary.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      s.isWarmup ? 'W' : '${i + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: s.isWarmup
                            ? AppColors.warning
                            : AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: s.weightCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'kg',
                      isDense: true,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: s.repsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'reps',
                      isDense: true,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    ),
                  ),
                ),
                if (_sets.length > 1)
                  IconButton(
                    icon: const Icon(Icons.close,
                        size: 18, color: AppColors.textMuted),
                    onPressed: () {
                      setState(() {
                        final removed = _sets.removeAt(i);
                        removed.dispose();
                      });
                    },
                  ),
              ],
            ),
          );
        }),

        const SizedBox(height: 8),
        const Text(
          'اضغط على رقم المجموعة لتحويلها إلى تسخين (W).',
          style: TextStyle(color: AppColors.textMuted, fontSize: 11),
        ),

        const SizedBox(height: 16),

        TextField(
          controller: _notesController,
          decoration: const InputDecoration(
            labelText: 'Notes (optional)',
            hintText: 'مثلاً: سهل المرة الجاية زود 2.5 كجم',
            prefixIcon: Icon(Icons.note_alt_outlined),
          ),
        ),

        const SizedBox(height: 22),

        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: _saving ? null : _saveLog,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.black,
                    ),
                  )
                : const Icon(Icons.save),
            label: Text(
              _saving
                  ? tr(context, 'Saving...', 'جاري الحفظ...')
                  : tr(context, 'Save Weight', 'حفظ الوزن'),
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _openRestTimer,
          icon: const Icon(Icons.timer),
          label: Text(tr(context, 'Start Rest Timer', 'مؤقت الراحة')),
        ),
      ],
    );
  }
}

class _SetDraft {
  final TextEditingController weightCtrl;
  final TextEditingController repsCtrl;
  bool isWarmup;

  _SetDraft({
    required String weight,
    required String reps,
  })  : weightCtrl = TextEditingController(text: weight),
        repsCtrl = TextEditingController(text: reps),
        isWarmup = false;

  void dispose() {
    weightCtrl.dispose();
    repsCtrl.dispose();
  }
}

class _MiniStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _MiniStat({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _WeightBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _WeightBadge({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _RestTimerSheet extends StatefulWidget {
  const _RestTimerSheet();

  @override
  State<_RestTimerSheet> createState() => _RestTimerSheetState();
}

class _RestTimerSheetState extends State<_RestTimerSheet> {
  int _totalSeconds = 90;
  int _remaining = 90;
  Timer? _timer;
  bool _running = false;

  void _start(int seconds) {
    _timer?.cancel();
    setState(() {
      _totalSeconds = seconds;
      _remaining = seconds;
      _running = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_remaining <= 1) {
        t.cancel();
        setState(() {
          _remaining = 0;
          _running = false;
        });
      } else {
        setState(() => _remaining--);
      }
    });
  }

  void _togglePause() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else if (_remaining > 0) {
      _start(_remaining);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mins = (_remaining ~/ 60).toString().padLeft(2, '0');
    final secs = (_remaining % 60).toString().padLeft(2, '0');
    final progress = _totalSeconds == 0 ? 0.0 : _remaining / _totalSeconds;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Rest Timer | مؤقت الراحة',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 140,
            height: 140,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 10,
                  backgroundColor: AppColors.surfaceElevated,
                  color: _remaining == 0 ? AppColors.success : AppColors.primary,
                ),
                Center(
                  child: Text(
                    _remaining == 0 ? 'GO! 💪' : '$mins:$secs',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [30, 60, 90, 120, 180].map((sec) {
              return ActionChip(
                label: Text('${sec}s'),
                onPressed: () => _start(sec),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    _timer?.cancel();
                    setState(() {
                      _remaining = _totalSeconds;
                      _running = false;
                    });
                  },
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _running || _remaining > 0 ? _togglePause : () => _start(90),
                  child: Text(_running ? 'Pause' : 'Start'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
