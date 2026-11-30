import 'package:material_ui/material_ui.dart';

import '../../../core/accessibility/accessibility_controller.dart';
import '../../../core/theme/rekan_theme.dart';
import '../../../core/widgets/rekan_avatar_badge.dart';
import '../data/rekan_models.dart';
import 'accessibility_settings_screen.dart';

/// 05 PROFILE (Tab 5: Profil Akademik Saya) — Live summary from Supabase,
/// clean academic monogram badge (NO cartoon icon), Edit 5-Step button, and Logout.
class RekanProfileTab extends StatelessWidget {
  const RekanProfileTab({
    super.key,
    required this.profile,
    required this.userEmail,
    required this.onEditProfile,
    required this.onLogout,
    required this.logoutBusy,
  });

  final StudentProfile? profile;
  final String? userEmail;
  final VoidCallback onEditProfile;
  final VoidCallback onLogout;
  final bool logoutBusy;

  @override
  Widget build(BuildContext context) {
    final p = profile;
    final displayName = p?.displayName ?? 'Mahasiswa Re:kan';

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
      children: [
        // Signature #ECFFB6 -> #D6FB00 -> #00545F Aura Profile Card (matching Jelajah & Peer Profile!)
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: RekanPalette.border, width: 1.2),
            boxShadow: RekanPalette.cardShadow,
          ),
          child: RekanAuraBackdrop.hero(
            borderRadius: BorderRadius.circular(25),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    RekanAvatarBadge(
                      name: displayName,
                      size: 56,
                      isOnline: true,
                      useBlueTone: true,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.4,
                              color: RekanPalette.deepTealDark,
                            ),
                          ),
                          if (userEmail != null && userEmail!.isNotEmpty)
                            Text(
                              userEmail!,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: RekanPalette.deepTeal,
                              ),
                            ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              if (p != null)
                                _Badge(p.intentLabel, RekanPalette.deepTeal),
                              if (p?.mbtiBadge != null)
                                _Badge(
                                  p!.mbtiBadge!,
                                  RekanPalette.deepTealDark,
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
        const SizedBox(height: 14),

        // Academic Summary Card (from Supabase `profiles`)
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: RekanPalette.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: RekanPalette.border),
            boxShadow: RekanPalette.softShadow,
          ),
          child: p == null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Profil Akademik Belum Dilengkapi',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Lengkapi 5 langkah onboarding agar rekan dengan mata kuliah & keahlian cocok dapat menemukanmu.',
                      style: TextStyle(fontSize: 13, color: RekanPalette.muted),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: onEditProfile,
                      child: const Text('Lengkapi Profil Akademik'),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ringkasan Profil Akademik',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: RekanPalette.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _InfoRow(
                      'Kampus',
                      p.universityName.isNotEmpty ? p.universityName : '-',
                    ),
                    _InfoRow(
                      'Prodi & Semester',
                      '${p.program.isNotEmpty ? p.program : "-"} · ${p.semesterLabel}',
                    ),
                    _InfoRow('Fokus Peran', p.roleFocus),
                    _InfoRow('Mode Belajar', p.studyModeLabel),
                    _InfoRow('Jadwal', p.availabilityLabel),
                    if (p.projectGoal.isNotEmpty)
                      _InfoRow('Target Proyek', p.projectGoal),
                    if (p.accessibilityNotes.isNotEmpty)
                      _InfoRow('Aksesibilitas', p.accessibilityNotes),
                    if (p.skills.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      const Text(
                        'Keahlian',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: RekanPalette.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: p.skills
                            .map(
                              (s) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: RekanPalette.blueTint,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: RekanPalette.blueSoft,
                                  ),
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
                    const SizedBox(height: 18),
                    RekanGradientButton(
                      label: 'Edit Profil Akademik',
                      icon: Icons.edit_outlined,
                      onPressed: onEditProfile,
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 14),

        // Pengaturan Disabilitas & Aksesibilitas entry
        ListenableBuilder(
          listenable: RekanAccessibilityController.instance,
          builder: (context, _) {
            final a11y = RekanAccessibilityController.instance.settings;
            final activeCount = a11y.activeLabels.length;
            final subtitle = a11y.enabled
                ? (activeCount > 0
                      ? a11y.activeLabels.join(' · ')
                      : 'Mode disabilitas aktif')
                : 'Teks besar, kontras tinggi, tombol tanpa swipe & fokus chat teks';

            return Material(
              color: RekanPalette.surface,
              borderRadius: BorderRadius.circular(22),
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AccessibilitySettingsScreen(),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: a11y.enabled
                          ? RekanPalette.deepTeal
                          : RekanPalette.border,
                      width: a11y.enabled ? 1.5 : 1.0,
                    ),
                    boxShadow: RekanPalette.softShadow,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: a11y.enabled
                              ? RekanPalette.deepTeal
                              : RekanPalette.blueTint,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.accessibility_new_rounded,
                          color: a11y.enabled
                              ? RekanPalette.lemonVivid
                              : RekanPalette.deepTeal,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Flexible(
                                  child: Text(
                                    'Pengaturan Disabilitas',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: RekanPalette.ink,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: a11y.enabled
                                        ? RekanPalette.lemonSoft
                                        : RekanPalette.background,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: a11y.enabled
                                          ? RekanPalette.deepTeal
                                          : RekanPalette.border,
                                    ),
                                  ),
                                  child: Text(
                                    a11y.enabled ? 'Aktif' : 'Normal',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: a11y.enabled
                                          ? RekanPalette.deepTealDark
                                          : RekanPalette.muted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: RekanPalette.muted,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: RekanPalette.muted,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 14),

        OutlinedButton(
          onPressed: logoutBusy ? null : onLogout,
          style: OutlinedButton.styleFrom(
            foregroundColor: RekanPalette.danger,
            side: const BorderSide(color: Color(0xFFFECACA), width: 1.4),
            backgroundColor: RekanPalette.dangerSoft,
          ),
          child: const Text('Keluar dari Akun'),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text, this.fg);
  final String text;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: RekanPalette.surface,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: fg),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);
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
            width: 118,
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
