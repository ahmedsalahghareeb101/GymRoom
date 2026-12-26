import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/glass_container.dart';
import '../../widgets/language_toggle_button.dart';

class _MemberStats {
  final String uid;
  final String name;
  final String photoUrl;
  int checkIns = 0;
  int prs = 0;
  int messages = 0;

  _MemberStats({
    required this.uid,
    required this.name,
    required this.photoUrl,
  });

  int get score => (checkIns * 10) + (prs * 25) + messages;
}

class SquadLeaderboardScreen extends StatelessWidget {
  final String roomId;
  final String roomName;

  const SquadLeaderboardScreen({
    super.key,
    required this.roomId,
    required this.roomName,
  });

  @override
  Widget build(BuildContext context) {
    final messagesRef = FirebaseFirestore.instance
        .collection('rooms')
        .doc(roomId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(300);

    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'Squad Leaderboard', 'ترتيب الشلة')),
        actions: const [
          LanguageToggleButton(),
          SizedBox(width: 6),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: messagesRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                tr(
                  context,
                  'Could not load leaderboard.',
                  'تعذر تحميل الترتيب.',
                ),
              ),
            );
          }

          final docs = snapshot.data?.docs ?? [];
          final statsMap = <String, _MemberStats>{};

          for (final doc in docs) {
            final data = doc.data();
            final uid = data['senderId']?.toString() ?? '';
            if (uid.isEmpty) continue;

            final name = data['senderName']?.toString() ?? 'Member';
            final photo = data['senderPhotoUrl']?.toString() ?? '';
            final type = data['type']?.toString() ?? 'text';

            final stats = statsMap.putIfAbsent(
              uid,
              () => _MemberStats(uid: uid, name: name, photoUrl: photo),
            );
            stats.messages += 1;
            if (type == 'checkin') stats.checkIns += 1;
            if (type == 'pr') stats.prs += 1;
          }

          final ranked = statsMap.values.toList()
            ..sort((a, b) => b.score.compareTo(a.score));

          if (ranked.isEmpty) {
            return Center(
              child: GlassContainer(
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.emoji_events_outlined,
                      size: 54,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tr(
                        context,
                        'No squad activity yet!',
                        'لسه مفيش نشاط في الجروب!',
                      ),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tr(
                        context,
                        'Post a Gym Check-in or share a PR to climb the board.',
                        'اعمل Check-in في الجيم أو شارك رقم قياسي عشان تتصدر الترتيب.',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Scoring Explanation Hero Card
              AnimatedEntrance(
                index: 0,
                child: GlassContainer(
                  padding: const EdgeInsets.all(18),
                  tintColor: AppColors.primary,
                  opacity: 0.1,
                  borderColor: AppColors.primary.withValues(alpha: 0.35),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.emoji_events_rounded,
                            color: AppColors.primary,
                            size: 26,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              roomName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        children: [
                          _ScoreChip(
                            label: tr(context, 'PR = +25 pts', 'رقم قياسي = +25'),
                            color: AppColors.primary,
                          ),
                          _ScoreChip(
                            label: tr(context, 'Check-in = +10 pts', 'حضور = +10'),
                            color: AppColors.accentOrange,
                          ),
                          _ScoreChip(
                            label: tr(context, 'Message = +1 pt', 'رسالة = +1'),
                            color: AppColors.secondary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              ...List.generate(ranked.length, (i) {
                final m = ranked[i];
                final rank = i + 1;
                Color rankColor = AppColors.textSecondary;
                if (rank == 1) rankColor = const Color(0xFFFFD700);
                if (rank == 2) rankColor = const Color(0xFFC0C0C0);
                if (rank == 3) rankColor = const Color(0xFFCD7F32);

                return AnimatedEntrance(
                  index: (i + 1).clamp(0, 8),
                  child: GlassContainer(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    tintColor: rank == 1 ? const Color(0xFFFFD700) : null,
                    opacity: rank == 1 ? 0.1 : 0.07,
                    borderColor: rank <= 3
                        ? rankColor.withValues(alpha: 0.45)
                        : Colors.white.withValues(alpha: 0.14),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: rankColor.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: rankColor.withValues(alpha: 0.5),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '#$rank',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                              color: rankColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                tr(
                                  context,
                                  '🔥 ${m.checkIns} check-ins • 🏆 ${m.prs} PRs • 💬 ${m.messages}',
                                  '🔥 ${m.checkIns} حضور • 🏆 ${m.prs} أرقام • 💬 ${m.messages}',
                                ),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${m.score} pts',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _ScoreChip extends StatelessWidget {
  final String label;
  final Color color;

  const _ScoreChip({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
