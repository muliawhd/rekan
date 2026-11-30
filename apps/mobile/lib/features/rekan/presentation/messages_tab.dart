import 'package:material_ui/material_ui.dart';

import '../../../core/accessibility/accessibility_controller.dart';
import '../../../core/theme/rekan_theme.dart';
import '../../../core/widgets/rekan_avatar_badge.dart';
import '../data/rekan_models.dart';
import '../data/supabase_rekan_repository.dart';

/// 04 GRUP & PESAN (Tab 4: Pesan) — 1-on-1 Chat Inbox, View Other User Profile,
/// and Add Peer to Group, 100% live via Supabase.
class RekanMessagesTab extends StatelessWidget {
  const RekanMessagesTab({
    super.key,
    required this.peers,
    required this.repository,
    required this.currentUserName,
    this.rooms = const [],
    this.onAddMemberToRoom,
  });

  final List<StudentProfile> peers;
  final RekanRepository repository;
  final String currentUserName;
  final List<CollaborationRoom> rooms;
  final Future<void> Function(String roomId, StudentProfile peer)?
  onAddMemberToRoom;

  void _openDirectChat(BuildContext context, StudentProfile peer) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DirectChatScreen(
          peer: peer,
          repository: repository,
          currentUserName: currentUserName,
          rooms: rooms,
          onAddMemberToRoom: onAddMemberToRoom,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
      children: [
        const Text(
          'Pesan 1-1 Antar Rekan',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: RekanPalette.ink,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Ketuk nama untuk chat, lihat profil akademik, atau masukan ke group.',
          style: TextStyle(fontSize: 13, color: RekanPalette.muted),
        ),
        const SizedBox(height: 14),
        if (peers.isEmpty)
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: RekanPalette.lemonWhiteGradient,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: RekanPalette.border),
            ),
            child: const Text(
              'Belum ada kontak rekan tersedia di Supabase.',
              textAlign: TextAlign.center,
              style: TextStyle(color: RekanPalette.muted),
            ),
          )
        else
          ...peers.map(
            (peer) => InkWell(
              onTap: () => _openDirectChat(context, peer),
              borderRadius: BorderRadius.circular(22),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: RekanPalette.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: RekanPalette.border),
                  boxShadow: RekanPalette.cardShadow,
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => showPeerProfileSheet(
                        context,
                        peer: peer,
                        rooms: rooms,
                        onAddMemberToRoom: onAddMemberToRoom,
                        onOpenChat: () => _openDirectChat(context, peer),
                      ),
                      child: RekanAvatarBadge(
                        name: peer.displayName,
                        size: 46,
                        isOnline: peer.isOnline,
                        useBlueTone: peer.intent == 'competition',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            peer.displayName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: RekanPalette.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${peer.roleFocus} · ${peer.program}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: RekanPalette.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Lihat Profil',
                      onPressed: () => showPeerProfileSheet(
                        context,
                        peer: peer,
                        rooms: rooms,
                        onAddMemberToRoom: onAddMemberToRoom,
                        onOpenChat: () => _openDirectChat(context, peer),
                      ),
                      icon: const Icon(
                        Icons.person_outline_rounded,
                        color: RekanPalette.blue,
                        size: 21,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Masukan ke Group',
                      onPressed: () => showAddToGroupSheet(
                        context,
                        peer: peer,
                        rooms: rooms,
                        onAddMemberToRoom: onAddMemberToRoom,
                      ),
                      icon: const Icon(
                        Icons.group_add_rounded,
                        color: RekanPalette.lemonDark,
                        size: 21,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Opens a detailed bottom sheet displaying another user's academic profile
/// along with quick actions to Chat or Add to a Group.
void showPeerProfileSheet(
  BuildContext context, {
  required StudentProfile peer,
  required List<CollaborationRoom> rooms,
  Future<void> Function(String roomId, StudentProfile peer)? onAddMemberToRoom,
  VoidCallback? onOpenChat,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      decoration: const BoxDecoration(
        color: RekanPalette.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 26),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: RekanPalette.borderStrong,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: RekanPalette.border, width: 1.2),
                boxShadow: RekanPalette.cardShadow,
              ),
              child: RekanAuraBackdrop.hero(
                borderRadius: BorderRadius.circular(23),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        RekanAvatarBadge(
                          name: peer.displayName,
                          size: 54,
                          isOnline: peer.isOnline,
                          useBlueTone: true,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                peer.displayName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.3,
                                  color: RekanPalette.deepTealDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${peer.universityShortName.isNotEmpty ? "${peer.universityShortName} · " : ""}${peer.program} · ${peer.semesterLabel}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: RekanPalette.deepTeal,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  _MiniBadge(
                                    peer.intentLabel,
                                    RekanPalette.deepTeal,
                                  ),
                                  _MiniBadge(
                                    peer.studyModeLabel,
                                    RekanPalette.ink,
                                  ),
                                  if (peer.mbtiBadge != null)
                                    _MiniBadge(
                                      peer.mbtiBadge!,
                                      RekanPalette.ink,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _ProfileDetailRow('Fokus Peran', peer.roleFocus),
            _ProfileDetailRow('Jadwal', peer.availabilityLabel),
            if (peer.projectGoal.isNotEmpty)
              _ProfileDetailRow('Target Proyek', peer.projectGoal),
            if (peer.bio.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                peer.bio,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: RekanPalette.inkSecondary,
                ),
              ),
            ],
            if (peer.skills.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text(
                'Keahlian & Skill',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: RekanPalette.ink,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: peer.skills
                    .map(
                      (s) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: RekanPalette.blueTint,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: RekanPalette.blueSoft),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              RekanPalette.iconForSkill(s.skill.name),
                              size: 13.5,
                              color: RekanPalette.blueDark,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              s.skill.name,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: RekanPalette.blueDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            if (peer.accessibilityNotes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: RekanPalette.blueTint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.accessibility_new_rounded,
                      size: 18,
                      color: RekanPalette.blue,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        peer.accessibilityNotes,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: RekanPalette.blueDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                if (onOpenChat != null) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        onOpenChat();
                      },
                      icon: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 17,
                      ),
                      label: const Text('Chat'),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  flex: 2,
                  child: RekanGradientButton(
                    label: 'Masukan ke Group',
                    icon: Icons.group_add_rounded,
                    height: 48,
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      showAddToGroupSheet(
                        context,
                        peer: peer,
                        rooms: rooms,
                        onAddMemberToRoom: onAddMemberToRoom,
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Opens a bottom sheet letting the user pick a Grup to add [peer] into.
void showAddToGroupSheet(
  BuildContext context, {
  required StudentProfile peer,
  required List<CollaborationRoom> rooms,
  Future<void> Function(String roomId, StudentProfile peer)? onAddMemberToRoom,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      decoration: const BoxDecoration(
        color: RekanPalette.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: RekanPalette.borderStrong,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Masukan ${peer.displayName} ke Group',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: RekanPalette.ink,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Pilih group tujuan agar rekan ini langsung bergabung.',
            style: TextStyle(fontSize: 12.5, color: RekanPalette.muted),
          ),
          const SizedBox(height: 14),
          if (rooms.isEmpty)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: RekanPalette.lemonWhiteGradient,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: RekanPalette.border),
              ),
              child: const Text(
                'Belum ada group tersedia. Buat group baru dulu di tab Group.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: RekanPalette.muted),
              ),
            )
          else
            ...rooms.map(
              (room) => InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  if (onAddMemberToRoom != null) {
                    await onAddMemberToRoom(room.id, peer);
                  }
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: RekanPalette.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: RekanPalette.border),
                    boxShadow: RekanPalette.softShadow,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          gradient: RekanPalette.lemonYellowGradient,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.groups_rounded,
                          color: RekanPalette.lemonInk,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              room.title,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: RekanPalette.ink,
                              ),
                            ),
                            Text(
                              '${room.courseCode} · ${room.nextSessionLabel}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: RekanPalette.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.add_circle_rounded,
                        color: RekanPalette.blue,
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

class DirectChatScreen extends StatefulWidget {
  const DirectChatScreen({
    super.key,
    required this.peer,
    required this.repository,
    required this.currentUserName,
    this.rooms = const [],
    this.onAddMemberToRoom,
  });

  final StudentProfile peer;
  final RekanRepository repository;
  final String currentUserName;
  final List<CollaborationRoom> rooms;
  final Future<void> Function(String roomId, StudentProfile peer)?
  onAddMemberToRoom;

  @override
  State<DirectChatScreen> createState() => _DirectChatScreenState();
}

class _DirectChatScreenState extends State<DirectChatScreen> {
  final _msgCtrl = TextEditingController();
  List<DirectMessageItem> _messages = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await widget.repository.fetchDirectMessages(widget.peer.id);
      if (mounted) {
        setState(() {
          _messages = list;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    _msgCtrl.clear();
    await widget.repository.sendDirectMessage(
      peerProfileId: widget.peer.id,
      senderName: widget.currentUserName,
      body: text,
    );
    await _load();
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final myUid = widget.repository.currentUserId;
    return Scaffold(
      backgroundColor: RekanPalette.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => showPeerProfileSheet(
            context,
            peer: widget.peer,
            rooms: widget.rooms,
            onAddMemberToRoom: widget.onAddMemberToRoom,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
            child: Row(
              children: [
                RekanAvatarBadge(
                  name: widget.peer.displayName,
                  size: 36,
                  isOnline: widget.peer.isOnline,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.peer.displayName,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Text(
                        'Ketuk untuk lihat profil',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: RekanPalette.blue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Masukan ke Group',
            onPressed: () => showAddToGroupSheet(
              context,
              peer: widget.peer,
              rooms: widget.rooms,
              onAddMemberToRoom: widget.onAddMemberToRoom,
            ),
            icon: const Icon(
              Icons.group_add_rounded,
              color: RekanPalette.lemonDark,
            ),
          ),
          IconButton(
            tooltip: 'Lihat Profil',
            onPressed: () => showPeerProfileSheet(
              context,
              peer: widget.peer,
              rooms: widget.rooms,
              onAddMemberToRoom: widget.onAddMemberToRoom,
            ),
            icon: const Icon(
              Icons.person_outline_rounded,
              color: RekanPalette.blue,
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: RekanAccessibilityController.instance,
        builder: (context, _) {
          final textFirst = RekanAccessibilityController
              .instance
              .settings
              .effectiveTextFirstChat;
          const quickReplies = [
            'Kita bahas lewat chat teks ya',
            'Boleh kirim rangkuman tertulis?',
            'Jadwal belajar kita catat di sini ya',
          ];

          return Column(
            children: [
              if (textFirst)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: const BoxDecoration(
                    color: RekanPalette.lemonSoft,
                    border: Border(
                      bottom: BorderSide(color: RekanPalette.border),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.hearing_disabled_rounded,
                        size: 17,
                        color: RekanPalette.deepTealDark,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Mode Fokus Chat Teks Aktif — utamakan diskusi tertulis & rangkuman',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: RekanPalette.deepTealDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: RekanPalette.blue,
                        ),
                      )
                    : _messages.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'Mulai chat dengan ${widget.peer.displayName} untuk atur jadwal belajar atau diskusi proyek.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: RekanPalette.muted),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _messages.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final m = _messages[index];
                          final isMe = m.senderUserId == myUid;
                          return Align(
                            alignment: isMe
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              constraints: const BoxConstraints(maxWidth: 280),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                gradient: isMe
                                    ? RekanPalette.lemonYellowGradient
                                    : null,
                                color: isMe ? null : RekanPalette.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isMe
                                      ? RekanPalette.lemonVivid
                                      : RekanPalette.border,
                                ),
                              ),
                              child: Text(
                                m.body,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: isMe
                                      ? RekanPalette.lemonInk
                                      : RekanPalette.ink,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              if (textFirst)
                Container(
                  color: RekanPalette.surface,
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: quickReplies
                          .map(
                            (chip) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ActionChip(
                                label: Text(
                                  chip,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: RekanPalette.deepTealDark,
                                  ),
                                ),
                                backgroundColor: RekanPalette.lemonSoft,
                                side: const BorderSide(
                                  color: RekanPalette.deepTeal,
                                ),
                                onPressed: () {
                                  _msgCtrl.text = chip;
                                  _send();
                                },
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
              Container(
                color: RekanPalette.surface,
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _msgCtrl,
                          onSubmitted: (_) => _send(),
                          decoration: const InputDecoration(
                            hintText: 'Tulis pesan...',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: _send,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(52, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        child: const Text('Kirim'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge(this.text, this.fg);
  final String text;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: RekanPalette.surface,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: fg),
      ),
    );
  }
}

class _ProfileDetailRow extends StatelessWidget {
  const _ProfileDetailRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: RekanPalette.muted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: RekanPalette.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
