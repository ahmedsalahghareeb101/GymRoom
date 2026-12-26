import 'package:flutter/material.dart';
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
import '../auth/login_screen.dart';
import '../exercises/exercise_library_screen.dart';
import '../nutrition/nutrition_screen.dart';
import '../profile/profile_screen.dart';
import '../rooms/room_screen.dart';
import '../weights/weight_tracker_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final RoomService _roomService = RoomService();

  Future<List<RoomModel>>? _roomsFuture;

  late final AnimationController _animationController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );

    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final user = context.read<AuthProvider>().user;

      if (user != null) {
        setState(() {
          _roomsFuture = _roomService.getUserRooms(user.uid);
        });
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _refreshRooms(String uid) {
    setState(() {
      _roomsFuture = _roomService.getUserRooms(uid);
    });
  }

  Future<void> _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProfileScreen(),
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _createRoom() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const _CreateRoomDialog(),
    );

    if (!mounted || result == null || (result['name'] ?? '').isEmpty) {
      return;
    }

    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    try {
      final room = await _roomService.createRoom(
        roomName: result['name']!,
        description: result['description'] ?? '',
        adminId: user.uid,
      );

      if (!mounted) return;

      _refreshRooms(user.uid);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Room created! Invite Code: ${room.inviteCode}',
          ),
          duration: const Duration(seconds: 6),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _joinRoom() async {
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const _JoinRoomDialog(),
    );

    if (!mounted || code == null || code.isEmpty) {
      return;
    }

    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    try {
      final room = await _roomService.joinRoom(
        inviteCode: code,
        userId: user.uid,
      );

      if (!mounted) return;

      _refreshRooms(user.uid);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('You joined ${room.roomName} successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not join room: $e')),
      );
    }
  }

  void _openRoom(RoomModel room) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RoomScreen(room: room),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    await context.read<AuthProvider>().logout();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        final user = auth.user;

        if (user == null) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        _roomsFuture ??= _roomService.getUserRooms(user.uid);

        return Scaffold(
          appBar: AppBar(
            title: const Row(
              children: [
                Icon(Icons.fitness_center, color: AppColors.primary, size: 24),
                SizedBox(width: 8),
                Text('GymRoom'),
              ],
            ),
            actions: [
              const LanguageToggleButton(),
              IconButton(
                onPressed: _openProfile,
                icon: const Icon(Icons.account_circle_outlined),
                tooltip: tr(context, 'My Profile', 'حسابي'),
              ),
              IconButton(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout),
                tooltip: tr(context, 'Logout', 'تسجيل الخروج'),
              ),
            ],
          ),
          body: FadeTransition(
            opacity: _fadeAnimation,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                // Welcome Hero Card
                AnimatedEntrance(
                  index: 0,
                  child: GlassContainer(
                    padding: const EdgeInsets.all(22),
                    borderRadius: 26,
                    blur: 22,
                    opacity: 0.09,
                    borderColor: Colors.white.withValues(alpha: 0.2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            BreathingGlow(
                              glowColor: AppColors.primary,
                              child: Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  gradient: AppColors.limeGradient,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  user.name.isNotEmpty
                                      ? user.name[0].toUpperCase()
                                      : 'G',
                                  style: const TextStyle(
                                    color: Color(0xFF0B0E12),
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr(
                                      context,
                                      'Welcome back, ${user.name}! 💪',
                                      'أهلاً بيك يا ${user.name}! 💪',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    user.email,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _createRoom,
                                icon: const Icon(Icons.add, size: 18),
                                label: Text(tr(context, 'Create Squad', 'إنشاء جروب')),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _joinRoom,
                                icon: const Icon(Icons.group_add, size: 18),
                                label: Text(tr(context, 'Join Squad', 'انضمام لجروب')),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                // Quick Personal Tools Grid
                Text(
                  tr(context, 'Quick Tools', 'الأدوات السريعة'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                GridView(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 260,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 124,
                  ),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    AnimatedEntrance(
                      index: 1,
                      child: _QuickToolTile(
                        title: tr(context, 'Exercises & Angles', 'التمارين والزوايا'),
                        subtitle: tr(context, 'Images & form guides', 'صور وشرح الأداء'),
                        icon: Icons.accessibility_new,
                        color: AppColors.accentOrange,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ExerciseLibraryScreen(),
                          ),
                        ),
                      ),
                    ),
                    AnimatedEntrance(
                      index: 2,
                      child: _QuickToolTile(
                        title: tr(context, 'Weights & PRs', 'الأوزان والأرقام'),
                        subtitle: tr(context, 'Track every lift', 'سجل أوزانك دايماً'),
                        icon: Icons.monitor_weight_outlined,
                        color: AppColors.primary,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const WeightTrackerScreen(),
                          ),
                        ),
                      ),
                    ),
                    AnimatedEntrance(
                      index: 3,
                      child: _QuickToolTile(
                        title: tr(context, 'Nutrition', 'التغذية والسعرات'),
                        subtitle: tr(context, 'Bulk & Cut calories', 'حاسبة تضخيم وتنشيف'),
                        icon: Icons.restaurant_menu,
                        color: AppColors.secondary,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NutritionScreen(),
                          ),
                        ),
                      ),
                    ),
                    AnimatedEntrance(
                      index: 4,
                      child: _QuickToolTile(
                        title: tr(context, 'AI Gym Coach', 'المدرب الذكي'),
                        subtitle: tr(context, 'Smart training assistant', 'مساعدك في التمرين والدايت'),
                        icon: Icons.auto_awesome,
                        color: AppColors.accentPurple,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AiCoachScreen(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Squads / Rooms Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tr(context, 'My Squads', 'جروبات الشلة'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _refreshRooms(user.uid),
                      icon: const Icon(Icons.refresh, size: 20),
                      color: AppColors.textSecondary,
                      tooltip: 'Refresh squads',
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                FutureBuilder<List<RoomModel>>(
                  future: _roomsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text('Error: ${snapshot.error}'),
                      );
                    }

                    final rooms = snapshot.data ?? [];

                    if (rooms.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.groups_outlined,
                                size: 42, color: AppColors.textMuted),
                            const SizedBox(height: 10),
                            Text(
                              tr(
                                context,
                                'No squads yet',
                                'لسه مش منضم لأي جروب',
                              ),
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              tr(
                                context,
                                'Create a squad or join with an invite code.',
                                'اعمل جروب جديد للشلة أو ادخل بكود الدعوة.',
                              ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return Column(
                      children: rooms.map((room) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            onTap: () => _openRoom(room),
                            leading: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                gradient: AppColors.limeGradient,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.groups,
                                color: Color(0xFF0B0E12),
                              ),
                            ),
                            title: Text(
                              room.roomName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Row(
                                children: [
                                  const Icon(Icons.person_outline,
                                      size: 14, color: AppColors.textMuted),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${room.memberCount} members',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  if (room.inviteCode.isNotEmpty) ...[
                                    const SizedBox(width: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceElevated,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        room.inviteCode,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              size: 15,
                              color: AppColors.textMuted,
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuickToolTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickToolTile({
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
                size: 64,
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

class _CreateRoomDialog extends StatefulWidget {
  const _CreateRoomDialog();

  @override
  State<_CreateRoomDialog> createState() => _CreateRoomDialogState();
}

class _CreateRoomDialogState extends State<_CreateRoomDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create Squad Room'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Squad Name',
              hintText: 'مثلاً: شلة الجيم 6 الصبح',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descController,
            decoration: const InputDecoration(
              labelText: 'Description (optional)',
              hintText: 'هدفنا PPL + Bulk',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final name = _nameController.text.trim();
            if (name.isNotEmpty) {
              Navigator.pop(context, {
                'name': name,
                'description': _descController.text.trim(),
              });
            }
          },
          child: const Text('Create'),
        ),
      ],
    );
  }
}

class _JoinRoomDialog extends StatefulWidget {
  const _JoinRoomDialog();

  @override
  State<_JoinRoomDialog> createState() => _JoinRoomDialogState();
}

class _JoinRoomDialogState extends State<_JoinRoomDialog> {
  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Join Squad Room'),
      content: TextField(
        controller: _codeController,
        autofocus: true,
        textCapitalization: TextCapitalization.characters,
        maxLength: 8,
        decoration: const InputDecoration(
          labelText: 'Invite Code',
          hintText: 'Enter 8-character code',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final code = _codeController.text.trim();
            if (code.isNotEmpty) {
              Navigator.pop(context, code);
            }
          },
          child: const Text('Join'),
        ),
      ],
    );
  }
}
