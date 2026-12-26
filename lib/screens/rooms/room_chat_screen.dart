import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_strings.dart';
import '../../providers/locale_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_container.dart';
import '../../widgets/language_toggle_button.dart';

class RoomChatScreen extends StatefulWidget {
  final String roomId;
  final String roomName;

  const RoomChatScreen({
    super.key,
    required this.roomId,
    required this.roomName,
  });

  @override
  State<RoomChatScreen> createState() => _RoomChatScreenState();
}

class _RoomChatScreenState extends State<RoomChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final Set<String> _markedReadIds = {};
  bool _sending = false;

  static const List<String> _quickMessagesEn = [
    "I'm at the gym! 🔥",
    'Who is training today? 💪',
    'Give me 10 mins!',
    'New PR unlocked! 🏆',
  ];

  static const List<String> _quickMessagesAr = [
    'أنا في الجيم 🔥',
    'مين جاي النهاردة؟ 💪',
    'استنوني 10 دقايق',
    'كسرنا PR جديد 🏆',
  ];

  CollectionReference<Map<String, dynamic>> get _messages =>
      FirebaseFirestore.instance
          .collection('rooms')
          .doc(widget.roomId)
          .collection('messages');

  Future<void> _sendMessage({String? customText, String type = 'text'}) async {
    final text = (customText ?? _messageController.text).trim();
    final user = FirebaseAuth.instance.currentUser;

    if (text.isEmpty || user == null || _sending) return;

    setState(() => _sending = true);
    if (customText == null) _messageController.clear();

    try {
      final senderName = user.displayName?.trim().isNotEmpty == true
          ? user.displayName!.trim()
          : user.email?.split('@').first ?? 'GymRoom User';

      await _messages.add({
        'senderId': user.uid,
        'senderName': senderName,
        'senderPhotoUrl': user.photoURL ?? '',
        'text': text,
        'type': type,
        'reactions': <String, int>{},
        'deliveredBy': <String>[],
        'readBy': <String>[],
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (mounted) {
        if (customText == null) _messageController.text = text;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              trRead(
                context,
                'Failed to send message. Try again.',
                'فشل إرسال الرسالة، حاول مرة أخرى.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  /// Marks other squad members' messages as delivered & seen when this user views the chat.
  void _markMessagesSeen(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    String? currentUserId,
  ) {
    if (currentUserId == null || docs.isEmpty) return;

    final batch = FirebaseFirestore.instance.batch();
    var hasUpdates = false;

    for (final doc in docs) {
      final data = doc.data();
      final senderId = data['senderId']?.toString();
      if (senderId == null || senderId == currentUserId) continue;
      if (_markedReadIds.contains(doc.id)) continue;

      final readBy = List<String>.from(
        (data['readBy'] as List?)?.map((e) => e.toString()) ?? const [],
      );
      final deliveredBy = List<String>.from(
        (data['deliveredBy'] as List?)?.map((e) => e.toString()) ?? const [],
      );

      final needsRead = !readBy.contains(currentUserId);
      final needsDelivered = !deliveredBy.contains(currentUserId);

      if (needsRead || needsDelivered) {
        _markedReadIds.add(doc.id);
        final updates = <String, dynamic>{};
        if (needsDelivered) {
          updates['deliveredBy'] = FieldValue.arrayUnion([currentUserId]);
        }
        if (needsRead) {
          updates['readBy'] = FieldValue.arrayUnion([currentUserId]);
        }
        batch.update(doc.reference, updates);
        hasUpdates = true;
      }
    }

    if (hasUpdates) {
      batch.commit().catchError((_) {});
    }
  }

  /// Builds WhatsApp/iMessage-style delivery & seen ticks:
  /// - Single grey/muted check: Sent
  /// - Double grey/muted check: Delivered
  /// - Double vivid blue check: Seen
  Widget _buildReceiptTicks(
    Map<String, dynamic> data,
    String? currentUserId, {
    bool onAccentBubble = false,
  }) {
    final hasTimestamp = data['createdAt'] is Timestamp;
    final deliveredBy = List<String>.from(
      (data['deliveredBy'] as List?)?.map((e) => e.toString()) ?? const [],
    )..remove(currentUserId);
    final readBy = List<String>.from(
      (data['readBy'] as List?)?.map((e) => e.toString()) ?? const [],
    )..remove(currentUserId);

    final isSeen = readBy.isNotEmpty;
    final isDelivered = isSeen || deliveredBy.isNotEmpty;

    if (!hasTimestamp) {
      return Icon(
        Icons.access_time_rounded,
        size: 13,
        color: onAccentBubble
            ? const Color(0xFF0A0D12).withValues(alpha: 0.45)
            : AppColors.textMuted,
      );
    }

    if (isSeen) {
      // Colored double check (Seen!) + count when multiple squad members saw it
      final color = onAccentBubble
          ? const Color(0xFFFFFFFF) // crisp bright white on neon blue bubble
          : const Color(0xFF00D4FF); // glowing neon blue on dark glass bubble
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.done_all_rounded, size: 15, color: color),
          if (readBy.length > 1) ...[
            const SizedBox(width: 2),
            Text(
              '${readBy.length}',
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ],
      );
    }

    if (isDelivered) {
      // Grey/muted double check (Delivered)
      return Icon(
        Icons.done_all_rounded,
        size: 15,
        color: onAccentBubble
            ? const Color(0xFF0A0D12).withValues(alpha: 0.52)
            : AppColors.textSecondary,
      );
    }

    // Single check (Sent)
    return Icon(
      Icons.check_rounded,
      size: 14,
      color: onAccentBubble
          ? const Color(0xFF0A0D12).withValues(alpha: 0.48)
          : AppColors.textMuted,
    );
  }

  Future<void> _reactToMessage(String docId, String emoji) async {
    try {
      await _messages.doc(docId).update({
        'reactions.$emoji': FieldValue.increment(1),
      });
    } catch (_) {}
  }

  void _showReactionPicker(String docId) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassContainer(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        borderRadius: 28,
        blur: 24,
        opacity: 0.14,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['🔥', '💪', '👏', '🏆', '😂'].map((emoji) {
            return InkWell(
              onTap: () {
                Navigator.pop(context);
                _reactToMessage(docId, emoji);
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 26)),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  String _formatTime(dynamic value) {
    if (value is! Timestamp) return '';
    final date = value.toDate().toLocal();
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  Widget _buildAvatar(String photoUrl, String name, {bool isMine = false}) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'G';
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isMine
            ? AppColors.limeGradient
            : const LinearGradient(
                colors: [Color(0xFF38BDF8), Color(0xFF6366F1)],
              ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.25),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (isMine ? AppColors.primary : AppColors.secondary)
                .withValues(alpha: 0.28),
            blurRadius: 10,
          ),
        ],
      ),
      child: photoUrl.isNotEmpty
          ? ClipOval(
              child: Image.network(
                photoUrl,
                width: 32,
                height: 32,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Center(
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Color(0xFF0B0E12),
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            )
          : Center(
              child: Text(
                initial,
                style: const TextStyle(
                  color: Color(0xFF0B0E12),
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
    );
  }

  Widget _buildMessage(
    String docId,
    Map<String, dynamic> data,
    bool isMine,
    String? currentUserId,
    bool isAr,
  ) {
    final senderName = data['senderName']?.toString() ?? 'Member';
    final photoUrl = data['senderPhotoUrl']?.toString() ?? '';
    final message = data['text']?.toString() ?? '';
    final type = data['type']?.toString() ?? 'text';
    final time = _formatTime(data['createdAt']);
    final reactions = data['reactions'] is Map
        ? Map<String, dynamic>.from(data['reactions'] as Map)
        : <String, dynamic>{};

    final isCheckin = type == 'checkin';
    final isPr = type == 'pr';
    final isSpecial = isCheckin || isPr;

    // Glassy spotlight card for Check-ins & Personal Records
    if (isSpecial) {
      final accent = isPr ? AppColors.primary : AppColors.accentOrange;
      final badgeIcon = isPr
          ? Icons.emoji_events_rounded
          : Icons.local_fire_department_rounded;
      final badgeLabel = isPr
          ? (isAr ? 'رقم قياسي جديد' : 'NEW PR')
          : (isAr ? 'حضور الجيم' : 'CHECK-IN');

      return GestureDetector(
        onLongPress: () => _showReactionPicker(docId),
        child: GlassContainer(
          margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          padding: const EdgeInsets.all(14),
          borderRadius: 22,
          blur: 20,
          tintColor: accent,
          opacity: 0.14,
          borderColor: accent.withValues(alpha: 0.48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildAvatar(photoUrl, senderName, isMine: isMine),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      senderName,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                        color: accent,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(badgeIcon, size: 13, color: accent),
                        const SizedBox(width: 4),
                        Text(
                          badgeLabel,
                          style: TextStyle(
                            color: accent,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                message,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (reactions.isNotEmpty)
                    Expanded(child: _buildReactionChips(reactions))
                  else
                    const Spacer(),
                  if (time.isNotEmpty)
                    Text(
                      time,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  if (isMine) ...[
                    const SizedBox(width: 5),
                    _buildReceiptTicks(data, currentUserId),
                  ],
                ],
              ),
            ],
          ),
        ),
      );
    }

    // Standard iPhone-style Glass Bubble
    final bubbleRadius = BorderRadius.only(
      topLeft: const Radius.circular(22),
      topRight: const Radius.circular(22),
      bottomLeft: Radius.circular(isMine ? 22 : 6),
      bottomRight: Radius.circular(isMine ? 6 : 22),
    );

    return GestureDetector(
      onLongPress: () => _showReactionPicker(docId),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: Row(
          mainAxisAlignment:
              isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isMine) ...[
              _buildAvatar(photoUrl, senderName),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.76,
                ),
                decoration: BoxDecoration(
                  borderRadius: bubbleRadius,
                  boxShadow: [
                    BoxShadow(
                      color: isMine
                          ? AppColors.primary.withValues(alpha: 0.16)
                          : Colors.black.withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 9),
                  decoration: BoxDecoration(
                    borderRadius: bubbleRadius,
                    gradient: isMine
                        ? LinearGradient(
                            colors: [
                              const Color(0xFF00D4FF).withValues(alpha: 0.94),
                              const Color(0xFF0088FF).withValues(alpha: 0.88),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : LinearGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.14),
                              const Color(0xFF141B29).withValues(alpha: 0.82),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                    border: Border.all(
                      color: isMine
                          ? Colors.white.withValues(alpha: 0.35)
                          : Colors.white.withValues(alpha: 0.18),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isMine) ...[
                        Text(
                          senderName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 11.5,
                            color: AppColors.secondary,
                          ),
                        ),
                        const SizedBox(height: 3),
                      ],
                      Text(
                        message,
                        style: TextStyle(
                          color: isMine
                              ? const Color(0xFF0A0D12)
                              : AppColors.textPrimary,
                          fontSize: 14.5,
                          fontWeight:
                              isMine ? FontWeight.w600 : FontWeight.w400,
                          height: 1.38,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (reactions.isNotEmpty) ...[
                            _buildReactionChips(reactions, onLight: isMine),
                            const SizedBox(width: 8),
                          ],
                          if (time.isNotEmpty)
                            Text(
                              time,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: isMine
                                    ? const Color(0xFF0A0D12)
                                        .withValues(alpha: 0.58)
                                    : AppColors.textMuted,
                              ),
                            ),
                          if (isMine) ...[
                            const SizedBox(width: 4),
                            _buildReceiptTicks(
                              data,
                              currentUserId,
                              onAccentBubble: true,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReactionChips(
    Map<String, dynamic> reactions, {
    bool onLight = false,
  }) {
    return Wrap(
      spacing: 5,
      runSpacing: 4,
      children: reactions.entries
          .where((e) => (e.value is num) && (e.value as num) > 0)
          .map((e) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: onLight
                      ? Colors.black.withValues(alpha: 0.14)
                      : Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: onLight
                        ? Colors.black.withValues(alpha: 0.12)
                        : Colors.white.withValues(alpha: 0.14),
                  ),
                ),
                child: Text(
                  '${e.key} ${e.value}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: onLight
                        ? const Color(0xFF0A0D12)
                        : AppColors.textPrimary,
                  ),
                ),
              ))
          .toList(),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final isAr = context.watch<LocaleProvider>().isArabic;
    final quickMessages = isAr ? _quickMessagesAr : _quickMessagesEn;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(68),
        child: AppBar(
          backgroundColor: const Color(0xFF101624).withValues(alpha: 0.88),
          titleSpacing: 0,
          title: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: AppColors.limeGradient,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.groups_rounded,
                  color: Color(0xFF0B0E12),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.roomName,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          tr(
                            context,
                            'Live • Sent / Delivered / Seen',
                            'مباشر • إرسال / استلام / قراءة',
                          ),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: const [
            LanguageToggleButton(),
            SizedBox(width: 6),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.10),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _messages
                  .orderBy('createdAt', descending: true)
                  .limit(100)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      tr(
                        context,
                        'Failed to load messages',
                        'تعذر تحميل الرسائل',
                      ),
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];

                // Automatically send delivered & seen receipts for others' messages
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _markMessagesSeen(docs, currentUserId);
                });

                if (docs.isEmpty) {
                  return Center(
                    child: GlassContainer(
                      margin: const EdgeInsets.all(28),
                      padding: const EdgeInsets.all(24),
                      borderRadius: 26,
                      blur: 22,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.18),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 32,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            tr(
                              context,
                              'Start the squad conversation!',
                              'ابدأ كلامك مع الشلة!',
                            ),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            tr(
                              context,
                              'Drop a gym check-in or share your PR.',
                              'ابعت إنك في الجيم أو شارك رقمك القياسي.',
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

                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data();
                    return _buildMessage(
                      doc.id,
                      data,
                      data['senderId'] == currentUserId,
                      currentUserId,
                      isAr,
                    );
                  },
                );
              },
            ),
          ),

          // Quick Glass Pills
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: quickMessages.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final text = quickMessages[i];
                return InkWell(
                  onTap: () => _sendMessage(
                    customText: text,
                    type: i == 0 ? 'checkin' : (i == 3 ? 'pr' : 'text'),
                  ),
                  borderRadius: BorderRadius.circular(20),
                  child: GlassContainer(
                    borderRadius: 20,
                    blur: 14,
                    opacity: 0.09,
                    boxShadow: const [],
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 8,
                    ),
                    child: Center(
                      child: Text(
                        text,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Floating iOS Glass Composer Bar
          SafeArea(
            top: false,
            child: GlassContainer(
              margin: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
              borderRadius: 30,
              blur: 24,
              opacity: 0.11,
              borderColor: Colors.white.withValues(alpha: 0.22),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => _sendMessage(),
                      style: const TextStyle(fontSize: 14.5),
                      decoration: InputDecoration(
                        hintText: tr(
                          context,
                          'Message your squad...',
                          'اكتب رسالة للشلة...',
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: _sending ? null : _sendMessage,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: AppColors.limeGradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: _sending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF0B0E12),
                              ),
                            )
                          : const Icon(
                              Icons.send_rounded,
                              color: Color(0xFF0B0E12),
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
}
