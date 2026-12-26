import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_strings.dart';
import '../../models/room_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/room_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/glass_container.dart';
import '../../widgets/language_toggle_button.dart';
import '../ai/ai_coach_screen.dart';
import '../exercises/exercise_library_screen.dart';
import '../nutrition/nutrition_screen.dart';
import '../weights/calculators_screen.dart';
import '../weights/weight_tracker_screen.dart';
import 'create_workout_schedule_screen.dart';
import 'personal_workout_screen.dart';
import 'room_chat_screen.dart';
import 'shared_workout_schedule_screen.dart';
import 'squad_leaderboard_screen.dart';
import 'workout_proposals_screen.dart';

class RoomScreen extends StatefulWidget {
  final RoomModel room;

  const RoomScreen({
    super.key,
    required this.room,
  });

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _fadeAnimation;

  RoomModel get room => widget.room;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _copyInviteCode() {
    Clipboard.setData(ClipboardData(text: room.inviteCode));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Invite code copied: ${room.inviteCode}')),
    );
  }

  Future<void> _checkInToGym() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final senderName = user.displayName?.trim().isNotEmpty == true
        ? user.displayName!.trim()
        : user.email?.split('@').first ?? 'Member';

    try {
      await FirebaseFirestore.instance
          .collection('rooms')
          .doc(room.roomId)
          .collection('messages')
          .add({
        'senderId': user.uid,
        'senderName': senderName,
        'senderPhotoUrl': user.photoURL ?? '',
        'text': '🔥 $senderName وصل الجيم دلوقتي! مين جاي يتمرن؟',
        'type': 'checkin',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Check-in posted to squad chat! 🔥'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not check in: $e')),
      );
    }
  }

  Future<void> _leaveRoom() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(trRead(context, 'Leave Squad?', 'مغادرة الجروب؟')),
        content: Text(
          trRead(
            context,
            'Are you sure you want to leave "${room.roomName}"?',
            'هل أنت متأكد أنك تريد مغادرة "${room.roomName}"؟',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(trRead(context, 'Cancel', 'إلغاء')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(trRead(context, 'Leave', 'مغادرة')),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await RoomService().leaveRoom(roomId: room.roomId, userId: user.uid);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            trRead(context, 'You left the squad.', 'تمت مغادرة الجروب.'),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  void _showRoomInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Squad Info'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: ${room.roomName}'),
            const SizedBox(height: 8),
            if (room.description.isNotEmpty) ...[
              Text('Description: ${room.description}'),
              const SizedBox(height: 8),
            ],
            Text('Members: ${room.memberCount}'),
            const SizedBox(height: 8),
            Text('Invite Code: ${room.inviteCode}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _copyInviteCode();
            },
            child: const Text('Copy Invite Code'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.watch<AuthProvider>().user?.uid;
    final isAdmin = currentUserId == room.adminId;

    return Scaffold(
      appBar: AppBar(
        title: Text(room.roomName),
        actions: [
          const LanguageToggleButton(),
          IconButton(
            onPressed: () => _showRoomInfo(context),
            icon: const Icon(Icons.info_outline),
            tooltip: tr(context, 'Room Info', 'معلومات الجروب'),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            // Hero Squad Card
            GlassContainer(
              padding: const EdgeInsets.all(20),
              borderRadius: 26,
              blur: 22,
              opacity: 0.09,
              borderColor: Colors.white.withValues(alpha: 0.2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          tr(
                            context,
                            '${room.memberCount} Members',
                            '${room.memberCount} أعضاء',
                          ),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: _copyInviteCode,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Text(
                                room.inviteCode,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.copy,
                                  size: 13, color: AppColors.textSecondary),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    room.roomName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (room.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      room.description,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _checkInToGym,
                          icon: const Icon(Icons.local_fire_department, size: 18),
                          label: Text(tr(context, "I'm at the Gym!", 'أنا في الجيم!')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton.filledTonal(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RoomChatScreen(
                              roomId: room.roomId,
                              roomName: room.roomName,
                            ),
                          ),
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.surfaceElevated,
                          foregroundColor: AppColors.primary,
                          padding: const EdgeInsets.all(14),
                        ),
                        icon: const Icon(Icons.chat_bubble_outline),
                        tooltip: 'Open Squad Chat',
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            Text(
              tr(context, 'Squad Hub', 'مركز الجروب'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),

            // 2-Column Feature Grid (responsive for phones & tablets)
            GridView(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 260,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 126,
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                AnimatedEntrance(
                  index: 1,
                  child: _HubCard(
                    title: tr(context, 'Squad Chat', 'شات الشلة'),
                    subtitle: tr(context, 'Real-time group chat', 'محادثة مباشرة للجروب'),
                    icon: Icons.chat_rounded,
                    color: AppColors.primary,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RoomChatScreen(
                          roomId: room.roomId,
                          roomName: room.roomName,
                        ),
                      ),
                    ),
                  ),
                ),
                AnimatedEntrance(
                  index: 2,
                  child: _HubCard(
                    title: tr(context, 'Exercises & Angles', 'التمارين والزوايا'),
                    subtitle: tr(context, 'Images & form guides', 'صور وزوايا التمارين'),
                    icon: Icons.accessibility_new_rounded,
                    color: AppColors.accentOrange,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ExerciseLibraryScreen(
                          roomId: room.roomId,
                        ),
                      ),
                    ),
                  ),
                ),
                AnimatedEntrance(
                  index: 3,
                  child: _HubCard(
                    title: tr(context, 'My Weights & PRs', 'الأوزان والأرقام'),
                    subtitle: tr(context, 'Last lift & records', 'آخر وزن وأعلى رقم'),
                    icon: Icons.monitor_weight_rounded,
                    color: AppColors.secondary,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => WeightTrackerScreen(
                          roomId: room.roomId,
                          roomName: room.roomName,
                        ),
                      ),
                    ),
                  ),
                ),
                AnimatedEntrance(
                  index: 4,
                  child: _HubCard(
                    title: tr(context, 'AI Gym Coach', 'المدرب الذكي'),
                    subtitle: tr(context, 'Plans, form & diet', 'تنظيم وزوايا ودايت'),
                    icon: Icons.auto_awesome_rounded,
                    color: AppColors.accentPurple,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AiCoachScreen(
                          roomName: room.roomName,
                        ),
                      ),
                    ),
                  ),
                ),
                AnimatedEntrance(
                  index: 5,
                  child: _HubCard(
                    title: tr(context, 'Nutrition', 'التغذية والسعرات'),
                    subtitle: tr(context, 'Bulk & Cut calculator', 'حاسبة تضخيم وتنشيف'),
                    icon: Icons.restaurant_menu_rounded,
                    color: AppColors.success,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NutritionScreen(),
                      ),
                    ),
                  ),
                ),
                AnimatedEntrance(
                  index: 6,
                  child: _HubCard(
                    title: tr(context, 'Shared Schedule', 'جدول الشلة'),
                    subtitle: tr(context, 'Approved squad plan', 'الجدول المعتمد للجروب'),
                    icon: Icons.calendar_month_rounded,
                    color: AppColors.accentPink,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SharedWorkoutScheduleScreen(room: room),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            Text(
              tr(context, 'Workout Planning', 'تنظيم الجدول'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),

            _ListSectionTile(
              title: tr(context, 'Personal Workout', 'جدولي الشخصي'),
              subtitle: tr(
                context,
                'Your own workout with images, angles & weights',
                'تمرينك الخاص مع الصور والزوايا وتسجيل الأوزان',
              ),
              icon: Icons.person_outline,
              color: AppColors.secondary,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PersonalWorkoutScreen(
                    roomId: room.roomId,
                    roomName: room.roomName,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _ListSectionTile(
              title: tr(context, 'Create / Propose Schedule', 'إنشاء / اقتراح جدول'),
              subtitle: isAdmin
                  ? tr(context, 'Edit and approve the squad schedule', 'عدّل واعتمد جدول الشلة فوراً')
                  : tr(context, 'Submit a shared schedule proposal', 'اقترح جدول تمرين مشترك للأدمن'),
              icon: Icons.add_task_rounded,
              color: AppColors.primary,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CreateWorkoutScheduleScreen(room: room),
                ),
              ),
            ),
            if (isAdmin) ...[
              const SizedBox(height: 10),
              _ListSectionTile(
                title: tr(context, 'Approval Requests', 'طلبات الموافقة'),
                subtitle: tr(
                  context,
                  'Review member schedule proposals',
                  'مراجعة اقتراحات جداول الأعضاء',
                ),
                icon: Icons.fact_check_rounded,
                color: AppColors.accentOrange,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WorkoutProposalsScreen(room: room),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            _ListSectionTile(
              title: tr(context, 'Squad Leaderboard', 'ترتيب الشلة والتحديات'),
              subtitle: tr(
                context,
                'Rankings by check-ins, PRs & activity',
                'الترتيب حسب الحضور والأرقام القياسية',
              ),
              icon: Icons.emoji_events_rounded,
              color: const Color(0xFFFFD700),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SquadLeaderboardScreen(
                    roomId: room.roomId,
                    roomName: room.roomName,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _ListSectionTile(
              title: tr(context, '1RM & Plate Calculator', 'حاسبة 1RM والطارات'),
              subtitle: tr(
                context,
                'Calculate max lift & barbell plates',
                'احسب أقصى وزن والطارات لكل جنب',
              ),
              icon: Icons.calculate_rounded,
              color: AppColors.accentPurple,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CalculatorsScreen(),
                ),
              ),
            ),
            if (!isAdmin) ...[
              const SizedBox(height: 10),
              _ListSectionTile(
                title: tr(context, 'Leave Squad', 'مغادرة الجروب'),
                subtitle: tr(
                  context,
                  'Remove yourself from this room',
                  'الخروج من هذا الجروب',
                ),
                icon: Icons.exit_to_app_rounded,
                color: AppColors.danger,
                onTap: _leaveRoom,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HubCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _HubCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ScaleTapCard(
      onTap: onTap,
      child: GlassContainer(
        padding: const EdgeInsets.all(14),
        borderRadius: 22,
        blur: 18,
        tintColor: color,
        opacity: 0.09,
        borderColor: Colors.white.withValues(alpha: 0.16),
        child: Stack(
          children: [
            Positioned(
              right: -10,
              bottom: -10,
              child: Icon(
                icon,
                size: 62,
                color: color.withValues(alpha: 0.08),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ListSectionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ListSectionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 14,
          color: AppColors.textMuted,
        ),
        onTap: onTap,
      ),
    );
  }
}
