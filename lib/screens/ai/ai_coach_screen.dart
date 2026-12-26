import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_strings.dart';
import '../../models/ai_message_model.dart';
import '../../models/nutrition_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../services/ai_coach_service.dart';
import '../../services/nutrition_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/language_toggle_button.dart';

class AiCoachScreen extends StatefulWidget {
  final String? roomName;

  const AiCoachScreen({
    super.key,
    this.roomName,
  });

  @override
  State<AiCoachScreen> createState() => _AiCoachScreenState();
}

class _AiCoachScreenState extends State<AiCoachScreen> {
  final AiCoachService _aiService = AiCoachService();
  final NutritionService _nutritionService = NutritionService();
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<AiMessageModel> _messages = [];
  NutritionProfile? _nutritionProfile;
  bool _thinking = false;

  static const List<String> _starterPrompts = [
    'اعملنا جدول PPL للشلة',
    'خطة تنشيف (Cut)',
    'خطة ضخامة نظيفة (Bulk)',
    'إيه زاوية الصدر العلوي؟',
    'الجهاز مشغول، إيه البديل؟',
    'وزني ثابت ومش بزيد',
  ];

  @override
  void initState() {
    super.initState();
    _loadContext();
    _messages.add(
      AiMessageModel(
        id: 'welcome',
        isUser: false,
        timestamp: DateTime.now(),
        text: '''أهلاً بيك في **GymRoom AI Coach** 🤖💪

أنا هنا عشان أساعدك أنت والشلة في:
• تنظيم جدول التمرين الأسبوعي للجروب.
• شرح **زوايا التمرين** والأداء الصح.
• بدائل التمارين لو جهاز مشغول أو لو وقفتوا في وزن.
• حساب السعرات والماكروز للـ **Bulk** أو الـ **Cut** ونظام غذائي جاهز.

اسألني أي حاجة أو اضغط على سؤال سريع تحت!''',
        quickSuggestions: _starterPrompts,
      ),
    );
  }

  Future<void> _loadContext() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final profile = await _nutritionService.getProfile(user.uid);
      if (mounted) {
        setState(() => _nutritionProfile = profile);
      }
    } catch (_) {}
  }

  Future<void> _send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _thinking) return;

    final userName = context.read<AuthProvider>().user?.name;

    setState(() {
      _messages.add(
        AiMessageModel(
          id: 'u_${DateTime.now().millisecondsSinceEpoch}',
          text: trimmed,
          isUser: true,
          timestamp: DateTime.now(),
        ),
      );
      _thinking = true;
    });
    _inputController.clear();
    _scrollToBottom();

    final reply = await _aiService.askCoach(
      question: trimmed,
      nutritionProfile: _nutritionProfile,
      roomName: widget.roomName,
      userName: userName,
    );

    if (!mounted) return;
    setState(() {
      _messages.add(
        AiMessageModel(
          id: 'a_${DateTime.now().millisecondsSinceEpoch}',
          text: reply,
          isUser: false,
          timestamp: DateTime.now(),
        ),
      );
      _thinking = false;
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _showApiKeyDialog() async {
    final ctrl =
        TextEditingController(text: AiCoachService.geminiApiKey ?? '');
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Live AI Key (Optional)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'التطبيق شغال بالفعل بمساعد ذكي محلي بدون أي مفتاح. لو عايز تربطه بـ Gemini Live API، أضف مفتاحك هنا:',
              textDirection: TextDirection.rtl,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Gemini API Key',
                hintText: 'AIza...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              AiCoachService.geminiApiKey = null;
              Navigator.pop(context, false);
            },
            child: const Text('Use Built-in'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save Key'),
          ),
        ],
      ),
    );

    if (save == true) {
      AiCoachService.geminiApiKey = ctrl.text.trim();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ctrl.text.trim().isNotEmpty
                  ? 'Gemini Live AI enabled!'
                  : 'Using built-in GymRoom AI Coach.',
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLive = AiCoachService.geminiApiKey?.trim().isNotEmpty == true;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                gradient: AppColors.purpleGradient,
                borderRadius: BorderRadius.circular(11),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentPurple.withValues(alpha: 0.35),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AI Gym Coach',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                Text(
                  isLive ? 'Gemini Live Connected' : 'Smart Coach Ready',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          const LanguageToggleButton(),
          IconButton(
            onPressed: _showApiKeyDialog,
            icon: const Icon(Icons.key_outlined),
            tooltip: tr(context, 'Optional Gemini API Key', 'مفتاح Gemini اختياري'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_thinking ? 1 : 0),
              itemBuilder: (context, index) {
                if (_thinking && index == _messages.length) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Coach is thinking...',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final msg = _messages[index];
                return _buildBubble(msg);
              },
            ),
          ),

          // Quick suggestions row
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: _starterPrompts.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final prompt = _starterPrompts[i];
                return ActionChip(
                  label: Text(prompt, style: const TextStyle(fontSize: 12)),
                  backgroundColor: AppColors.surfaceElevated,
                  side: const BorderSide(color: AppColors.border),
                  onPressed: () => _send(prompt),
                );
              },
            ),
          ),

          // Input bar
          SafeArea(
            top: false,
            child: Container(
              margin: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: AppColors.accentPurple.withValues(alpha: 0.4),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      minLines: 1,
                      maxLines: 3,
                      textDirection: context.watch<LocaleProvider>().isArabic
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      onSubmitted: _send,
                      decoration: InputDecoration(
                        hintText: tr(
                          context,
                          'Ask your coach about workouts or diet...',
                          'اسأل الكوتش عن التمرين أو الدايت...',
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: _thinking
                        ? null
                        : () => _send(_inputController.text),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: AppColors.purpleGradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accentPurple.withValues(alpha: 0.35),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBubble(AiMessageModel msg) {
    final isUser = msg.isUser;
    return AnimatedEntrance(
      index: 0,
      offsetY: 14,
      duration: const Duration(milliseconds: 280),
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.85,
          ),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: isUser
                ? const LinearGradient(
                    colors: [Color(0xFF00D4FF), Color(0xFF0088FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : LinearGradient(
                    colors: [
                      AppColors.surfaceElevated.withValues(alpha: 0.96),
                      AppColors.surface.withValues(alpha: 0.92),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: Radius.circular(isUser ? 20 : 5),
              bottomRight: Radius.circular(isUser ? 5 : 20),
            ),
            border: Border.all(
              color: isUser
                  ? AppColors.primary.withValues(alpha: 0.65)
                  : AppColors.accentPurple.withValues(alpha: 0.35),
            ),
            boxShadow: [
              BoxShadow(
                color: isUser
                    ? AppColors.primary.withValues(alpha: 0.14)
                    : Colors.black.withValues(alpha: 0.22),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: SelectableText(
            msg.text.replaceAll('**', ''),
            textDirection: context.watch<LocaleProvider>().isArabic
                ? TextDirection.rtl
                : TextDirection.ltr,
            style: TextStyle(
              color: isUser ? const Color(0xFF0A0D12) : AppColors.textPrimary,
              fontSize: 14,
              height: 1.5,
              fontWeight: isUser ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
