import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/accessibility/accessibility_controller.dart';
import '../../../core/theme/rekan_theme.dart';
import '../../../core/widgets/rekan_avatar_badge.dart';
import '../../../core/widgets/rekan_illustrations.dart';
import '../../../core/widgets/rekan_logo.dart';
import '../data/rekan_models.dart';

/// 03 DISCOVER (Tab 1: Jelajah) — Interactive Left/Right Swipeable Academic Deck
/// (dating-app swipe UX adapted for academic peers: project goal, icons, & skill pills)
/// + Open Course Discussion Hub, backed 100% by live Supabase Postgres data.
class RekanDiscoverTab extends StatefulWidget {
  const RekanDiscoverTab({
    super.key,
    required this.profiles,
    required this.courses,
    required this.discussions,
    required this.bookmarkedIds,
    required this.onToggleBookmark,
    required this.onSendInvitation,
    required this.onCreateDiscussion,
    required this.onOpenSearch,
    required this.onOpenCollab,
    required this.onOpenChatWith,
    required this.onRefresh,
  });

  final List<StudentProfile> profiles;
  final List<CourseItem> courses;
  final List<CourseDiscussionItem> discussions;
  final Set<String> bookmarkedIds;
  final Future<void> Function(String profileId) onToggleBookmark;
  final Future<void> Function(
    StudentProfile target,
    String intent,
    String goalNote,
  )
  onSendInvitation;
  final Future<void> Function(String courseId, String title, String body)
  onCreateDiscussion;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenCollab;
  final ValueChanged<StudentProfile> onOpenChatWith;
  final Future<void> Function() onRefresh;

  @override
  State<RekanDiscoverTab> createState() => _RekanDiscoverTabState();
}

class _RekanDiscoverTabState extends State<RekanDiscoverTab>
    with SingleTickerProviderStateMixin {
  String _intentFilter = 'all';
  int _deckIndex = 0;

  // Interactive swipe card state
  Offset _dragOffset = Offset.zero;
  bool _isAnimatingOut = false;
  late final AnimationController _swipeAnim;
  Offset _animStartOffset = Offset.zero;
  Offset _animEndOffset = Offset.zero;
  VoidCallback? _onAnimComplete;

  @override
  void initState() {
    super.initState();
    _swipeAnim =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 260),
        )..addListener(() {
          setState(() {
            _dragOffset = Offset.lerp(
              _animStartOffset,
              _animEndOffset,
              Curves.easeOutCubic.transform(_swipeAnim.value),
            )!;
          });
        });
    _swipeAnim.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        final cb = _onAnimComplete;
        _onAnimComplete = null;
        _isAnimatingOut = false;
        cb?.call();
      }
    });
  }

  @override
  void dispose() {
    _swipeAnim.dispose();
    super.dispose();
  }

  List<StudentProfile> get _filteredProfiles {
    return widget.profiles.where((p) {
      if (_intentFilter == 'all') return true;
      return p.intent == _intentFilter || p.intent == 'both';
    }).toList();
  }

  void _animateCardTo(Offset target, {VoidCallback? onDone}) {
    _animStartOffset = _dragOffset;
    _animEndOffset = target;
    _onAnimComplete = onDone;
    _swipeAnim.forward(from: 0);
  }

  void _triggerSwipeLeft() {
    if (_isAnimatingOut) return;
    _isAnimatingOut = true;
    _animateCardTo(
      const Offset(-460, 24),
      onDone: () {
        if (!mounted) return;
        setState(() {
          _dragOffset = Offset.zero;
          _deckIndex++;
        });
      },
    );
  }

  void _triggerSwipeRight(StudentProfile candidate) {
    if (_isAnimatingOut) return;
    _isAnimatingOut = true;
    _animateCardTo(
      const Offset(460, -18),
      onDone: () {
        if (!mounted) return;
        setState(() {
          _dragOffset = Offset.zero;
          _deckIndex++;
        });
        widget.onOpenChatWith(candidate);
      },
    );
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_isAnimatingOut) return;
    setState(() {
      _dragOffset += details.delta;
    });
  }

  void _onPanEnd(DragEndDetails details, StudentProfile candidate) {
    if (_isAnimatingOut) return;
    const threshold = 95.0;
    if (_dragOffset.dx > threshold) {
      _triggerSwipeRight(candidate);
    } else if (_dragOffset.dx < -threshold) {
      _triggerSwipeLeft();
    } else {
      _animateCardTo(Offset.zero);
    }
  }

  void _openCandidateDetail(StudentProfile profile) {
    final isSaved = widget.bookmarkedIds.contains(profile.id);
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
              Row(
                children: [
                  RekanAvatarBadge(
                    name: profile.displayName,
                    size: 56,
                    isOnline: profile.isOnline,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.displayName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: RekanPalette.ink,
                          ),
                        ),
                        Text(
                          '${profile.universityShortName.isNotEmpty ? "${profile.universityShortName} · " : ""}${profile.program} · ${profile.semesterLabel}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: RekanPalette.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (profile.mbtiBadge != null)
                    _PillTag(
                      label: profile.mbtiBadge!,
                      bg: RekanPalette.yellowTint,
                      fg: RekanPalette.lemonInk,
                      border: RekanPalette.yellowSoft,
                    ),
                ],
              ),
              if (profile.projectGoal.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: RekanPalette.lemonWhiteGradient,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: RekanPalette.lemonSoft),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TARGET KOLABORASI',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: RekanPalette.lemonDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile.projectGoal,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: RekanPalette.lemonInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (profile.bio.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  profile.bio,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    color: RekanPalette.inkSecondary,
                  ),
                ),
              ],
              if (profile.skills.isNotEmpty) ...[
                const SizedBox(height: 14),
                const Text(
                  'Keahlian',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: profile.skills
                      .map(
                        (s) => _PillTag(
                          icon: RekanPalette.iconForSkill(s.skill.name),
                          label: s.skill.name,
                          bg: RekanPalette.blueTint,
                          fg: RekanPalette.blueDark,
                          border: RekanPalette.blueSoft,
                        ),
                      )
                      .toList(),
                ),
              ],
              if (profile.accessibilityNotes.isNotEmpty) ...[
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
                          profile.accessibilityNotes,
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
                  OutlinedButton(
                    onPressed: () async {
                      Navigator.of(ctx).pop();
                      await widget.onToggleBookmark(profile.id);
                    },
                    child: Text(isSaved ? 'Tersimpan' : 'Simpan'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: RekanGradientButton(
                      label: 'Chat',
                      icon: Icons.chat_bubble_rounded,
                      height: 48,
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        widget.onOpenChatWith(profile);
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

  @override
  Widget build(BuildContext context) {
    final list = _filteredProfiles;
    final activeIndex = list.isEmpty ? 0 : _deckIndex % list.length;
    final activeCandidate = list.isEmpty ? null : list[activeIndex];
    final nextCandidate = list.length > 1
        ? list[(activeIndex + 1) % list.length]
        : null;

    final swipeProgress = (_dragOffset.dx / 130.0).clamp(-1.0, 1.0);
    final angle = swipeProgress * 0.14;

    return RefreshIndicator(
      color: RekanPalette.blue,
      onRefresh: widget.onRefresh,
      child: CustomScrollView(
        slivers: [
          // Top Header Bar with subtle lemon-white wash
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RekanPalette.lemonWhiteGradient,
                border: Border(
                  bottom: BorderSide(color: RekanPalette.border, width: 0.8),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
              child: Row(
                children: [
                  const RekanLogo.header(),
                  const Spacer(),
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: widget.onOpenSearch,
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: RekanPalette.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: RekanPalette.border),
                        boxShadow: RekanPalette.softShadow,
                      ),
                      child: const Icon(
                        Icons.search_rounded,
                        color: RekanPalette.ink,
                        size: 21,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Smooth rounded Intent Category Pills
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
              child: Row(
                children: [
                  _IntentTile(
                    categoryId: 'all',
                    label: 'Semua',
                    selected: _intentFilter == 'all',
                    onTap: () => setState(() {
                      _intentFilter = 'all';
                      _deckIndex = 0;
                    }),
                  ),
                  const SizedBox(width: 8),
                  _IntentTile(
                    categoryId: 'study',
                    label: 'Study Group',
                    selected: _intentFilter == 'study_group',
                    onTap: () => setState(() {
                      _intentFilter = 'study_group';
                      _deckIndex = 0;
                    }),
                  ),
                  const SizedBox(width: 8),
                  _IntentTile(
                    categoryId: 'lomba',
                    label: 'Tim Lomba',
                    selected: _intentFilter == 'competition',
                    onTap: () => setState(() {
                      _intentFilter = 'competition';
                      _deckIndex = 0;
                    }),
                  ),
                  const SizedBox(width: 8),
                  _IntentTile(
                    categoryId: 'riset',
                    label: 'Riset',
                    selected: _intentFilter == 'research',
                    onTap: () => setState(() {
                      _intentFilter = 'research';
                      _deckIndex = 0;
                    }),
                  ),
                ],
              ),
            ),
          ),

          // Section Title + Counter
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Jelajah Rekan Akademik',
                      style: TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w900,
                        color: RekanPalette.ink,
                      ),
                    ),
                  ),
                  if (list.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: RekanPalette.blueTint,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${activeIndex + 1} / ${list.length}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: RekanPalette.blue,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Interactive Tinder/Bumble-style Stacked Swipe Deck!
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: activeCandidate == null
                  ? Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: RekanPalette.surface,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: RekanPalette.border),
                      ),
                      child: const Text(
                        'Belum ada kandidat rekan pada kategori ini di Supabase.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: RekanPalette.muted),
                      ),
                    )
                  : ListenableBuilder(
                      listenable: RekanAccessibilityController.instance,
                      builder: (context, _) {
                        final noSwipeMode = RekanAccessibilityController
                            .instance
                            .settings
                            .effectiveReduceMotion;
                        return Column(
                          children: [
                            Stack(
                              alignment: Alignment.topCenter,
                              children: [
                                // Background peeking next card
                                if (nextCandidate != null)
                                  Transform.translate(
                                    offset: const Offset(0, 12),
                                    child: Transform.scale(
                                      scale: 0.94,
                                      child: IgnorePointer(
                                        child: Opacity(
                                          opacity: 0.65,
                                          child: _SwipeAcademicCard(
                                            profile: nextCandidate,
                                            swipeProgress: 0,
                                            onTap: () {},
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                // Foreground card (draggable in normal mode, static in no-swipe disability mode)
                                GestureDetector(
                                  onPanUpdate: noSwipeMode
                                      ? null
                                      : _onPanUpdate,
                                  onPanEnd: noSwipeMode
                                      ? null
                                      : (details) =>
                                            _onPanEnd(details, activeCandidate),
                                  child: Transform.translate(
                                    offset: noSwipeMode
                                        ? Offset.zero
                                        : _dragOffset,
                                    child: Transform.rotate(
                                      angle: noSwipeMode ? 0 : angle,
                                      child: _SwipeAcademicCard(
                                        profile: activeCandidate,
                                        swipeProgress: noSwipeMode
                                            ? 0
                                            : swipeProgress,
                                        onTap: () => _openCandidateDetail(
                                          activeCandidate,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),

                            if (noSwipeMode) ...[
                              // Accessible Large No-Swipe Action Buttons
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _triggerSwipeLeft,
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size.fromHeight(52),
                                        foregroundColor: RekanPalette.danger,
                                        backgroundColor:
                                            RekanPalette.dangerSoft,
                                        side: const BorderSide(
                                          color: RekanPalette.danger,
                                          width: 1.5,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                      ),
                                      icon: const Icon(Icons.close_rounded),
                                      label: const Text(
                                        'Lewati',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: FilledButton.icon(
                                      onPressed: () =>
                                          _triggerSwipeRight(activeCandidate),
                                      style: FilledButton.styleFrom(
                                        minimumSize: const Size.fromHeight(52),
                                        backgroundColor: RekanPalette.deepTeal,
                                        foregroundColor:
                                            RekanPalette.lemonVivid,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.chat_bubble_rounded,
                                      ),
                                      label: const Text(
                                        'Chat',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => widget.onToggleBookmark(
                                        activeCandidate.id,
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size.fromHeight(44),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                      ),
                                      icon: Icon(
                                        widget.bookmarkedIds.contains(
                                              activeCandidate.id,
                                            )
                                            ? Icons.bookmark_rounded
                                            : Icons.bookmark_border_rounded,
                                        size: 18,
                                      ),
                                      label: Text(
                                        widget.bookmarkedIds.contains(
                                              activeCandidate.id,
                                            )
                                            ? 'Tersimpan'
                                            : 'Simpan',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () =>
                                          _openCandidateDetail(activeCandidate),
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size.fromHeight(44),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.info_outline_rounded,
                                        size: 18,
                                      ),
                                      label: const Text('Detail Profil'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Mode Tombol Besar Aktif · Navigasi tanpa perlu geser kartu',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: RekanPalette.deepTeal,
                                ),
                              ),
                            ] else ...[
                              // Classic Circular Swipe Action Controls (Left Skip / Bookmark / Info / Right Chat)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _RoundActionButton(
                                    tooltip: 'Lewati',
                                    icon: Icons.close_rounded,
                                    size: 56,
                                    bgColor: RekanPalette.surface,
                                    borderColor: const Color(0xFFFECACA),
                                    iconColor: RekanPalette.danger,
                                    onTap: _triggerSwipeLeft,
                                  ),
                                  const SizedBox(width: 14),
                                  _RoundActionButton(
                                    tooltip: 'Simpan Bookmark',
                                    icon:
                                        widget.bookmarkedIds.contains(
                                          activeCandidate.id,
                                        )
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    size: 48,
                                    bgColor:
                                        widget.bookmarkedIds.contains(
                                          activeCandidate.id,
                                        )
                                        ? RekanPalette.blueTint
                                        : RekanPalette.surface,
                                    borderColor: RekanPalette.blueSoft,
                                    iconColor: RekanPalette.blue,
                                    onTap: () => widget.onToggleBookmark(
                                      activeCandidate.id,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  _RoundActionButton(
                                    tooltip: 'Detail Profil',
                                    icon: Icons.info_outline_rounded,
                                    size: 48,
                                    bgColor: RekanPalette.surface,
                                    borderColor: RekanPalette.borderStrong,
                                    iconColor: RekanPalette.inkSecondary,
                                    onTap: () =>
                                        _openCandidateDetail(activeCandidate),
                                  ),
                                  const SizedBox(width: 14),
                                  _RoundActionButton(
                                    tooltip: 'Chat',
                                    icon: Icons.chat_bubble_rounded,
                                    size: 60,
                                    gradient: RekanPalette.lemonYellowGradient,
                                    borderColor: RekanPalette.lemonVivid,
                                    iconColor: RekanPalette.lemonInk,
                                    onTap: () =>
                                        _triggerSwipeRight(activeCandidate),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.arrow_back_rounded,
                                    size: 14,
                                    color: RekanPalette.danger,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Geser kiri lewati  ·  Geser kanan chat',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: RekanPalette.muted,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 14,
                                    color: RekanPalette.lemonDark,
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 24),
                          ],
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SwipeAcademicCard extends StatelessWidget {
  const _SwipeAcademicCard({
    required this.profile,
    required this.swipeProgress,
    required this.onTap,
  });

  final StudentProfile profile;
  final double swipeProgress; // -1.0 (left) .. 1.0 (right)
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final showRightStamp = swipeProgress > 0.18;
    final showLeftStamp = swipeProgress < -0.18;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: RekanPalette.surface,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: showRightStamp
                ? RekanPalette.lemonVivid
                : (showLeftStamp ? RekanPalette.danger : RekanPalette.border),
            width: (showRightStamp || showLeftStamp) ? 2.0 : 1.2,
          ),
          boxShadow: RekanPalette.cardShadow,
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Atmospheric #ECFFB6 -> #D6FB00 -> #00545F Hero Banner
                RekanAuraBackdrop.hero(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(27),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: RekanPalette.surface,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    RekanPalette.iconForIntent(profile.intent),
                                    size: 14,
                                    color: RekanPalette.deepTeal,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    profile.intentLabel.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: RekanPalette.deepTeal,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    profile.studyMode == 'online'
                                        ? Icons.wifi_rounded
                                        : Icons.location_on_outlined,
                                    size: 13,
                                    color: RekanPalette.deepTealDark,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    profile.studyModeLabel,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: RekanPalette.deepTealDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.78),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            profile.projectGoal.isNotEmpty
                                ? profile.projectGoal
                                : 'Mencari rekan ${profile.intentLabel.toLowerCase()} di bidang ${profile.program}',
                            style: const TextStyle(
                              fontSize: 15.5,
                              height: 1.28,
                              fontWeight: FontWeight.w800,
                              color: RekanPalette.deepTealDark,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Card Body: Clean Monogram + Campus/Role Icons + Skill Pills with Icons
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          RekanAvatarBadge(
                            name: profile.displayName,
                            size: 50,
                            isOnline: profile.isOnline,
                            useBlueTone: true,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.displayName,
                                  style: const TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w900,
                                    color: RekanPalette.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.school_outlined,
                                      size: 14,
                                      color: RekanPalette.muted,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        '${profile.universityShortName.isNotEmpty ? "${profile.universityShortName} · " : ""}${profile.program} · ${profile.semesterLabel}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: RekanPalette.muted,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (profile.mbtiBadge != null)
                            _PillTag(
                              label: profile.mbtiBadge!,
                              bg: RekanPalette.yellowTint,
                              fg: RekanPalette.lemonInk,
                              border: RekanPalette.yellowSoft,
                            ),
                        ],
                      ),

                      if (profile.bio.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          profile.bio,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.42,
                            color: RekanPalette.inkSecondary,
                          ),
                        ),
                      ],

                      // Skills with Icons (prominently featured!)
                      if (profile.skills.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        const Text(
                          'KEAHLIAN & SKILL',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: RekanPalette.muted,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Wrap(
                          spacing: 7,
                          runSpacing: 7,
                          children: profile.skills
                              .map(
                                (s) => _PillTag(
                                  icon: RekanPalette.iconForSkill(s.skill.name),
                                  label: s.skill.name,
                                  bg: RekanPalette.blueTint,
                                  fg: RekanPalette.blueDark,
                                  border: RekanPalette.blueSoft,
                                ),
                              )
                              .toList(),
                        ),
                      ],

                      const SizedBox(height: 14),
                      // Compact Role & Schedule Info Pills
                      Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        children: [
                          _MetaIconRow(
                            icon: Icons.badge_outlined,
                            text: profile.roleFocus,
                          ),
                          _MetaIconRow(
                            icon: Icons.schedule_rounded,
                            text: profile.availabilityLabel,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Dynamic tilted swipe stamps (dating-app style visual feedback!)
            if (showRightStamp)
              Positioned(
                top: 20,
                left: 18,
                child: Opacity(
                  opacity: swipeProgress.abs().clamp(0.0, 1.0),
                  child: Transform.rotate(
                    angle: -math.pi / 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: RekanPalette.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: RekanPalette.lemonVivid,
                          width: 2.5,
                        ),
                      ),
                      child: const Text(
                        'CHAT',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: RekanPalette.lemonDark,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (showLeftStamp)
              Positioned(
                top: 20,
                right: 18,
                child: Opacity(
                  opacity: swipeProgress.abs().clamp(0.0, 1.0),
                  child: Transform.rotate(
                    angle: math.pi / 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: RekanPalette.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: RekanPalette.danger,
                          width: 2.5,
                        ),
                      ),
                      child: const Text(
                        'LEWATI',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: RekanPalette.danger,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RoundActionButton extends StatelessWidget {
  const _RoundActionButton({
    required this.tooltip,
    required this.icon,
    required this.size,
    required this.borderColor,
    required this.iconColor,
    required this.onTap,
    this.bgColor,
    this.gradient,
  });

  final String tooltip;
  final IconData icon;
  final double size;
  final Color borderColor;
  final Color iconColor;
  final VoidCallback onTap;
  final Color? bgColor;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: gradient == null ? bgColor : null,
              gradient: gradient,
              shape: BoxShape.circle,
              border: Border.all(color: borderColor, width: 1.5),
              boxShadow: RekanPalette.softShadow,
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: iconColor, size: size * 0.45),
          ),
        ),
      ),
    );
  }
}

class _MetaIconRow extends StatelessWidget {
  const _MetaIconRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: RekanPalette.lemonDark),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: RekanPalette.inkSecondary,
          ),
        ),
      ],
    );
  }
}

class _IntentTile extends StatelessWidget {
  const _IntentTile({
    required this.categoryId,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String categoryId;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            gradient: selected ? RekanPalette.lemonWhiteGradient : null,
            color: selected ? null : RekanPalette.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? RekanPalette.blue : RekanPalette.border,
              width: selected ? 1.8 : 1.0,
            ),
            boxShadow: selected ? const [] : RekanPalette.softShadow,
          ),
          child: Column(
            children: [
              CategoryVectorArt(categoryId: categoryId, size: 28),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? RekanPalette.blue : RekanPalette.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillTag extends StatelessWidget {
  const _PillTag({
    this.icon,
    required this.label,
    required this.bg,
    required this.fg,
    required this.border,
  });

  final IconData? icon;
  final String label;
  final Color bg;
  final Color fg;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13.5, color: fg),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
