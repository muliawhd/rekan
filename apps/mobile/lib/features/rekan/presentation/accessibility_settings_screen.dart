import 'package:material_ui/material_ui.dart';

import '../../../core/accessibility/accessibility_controller.dart';
import '../../../core/theme/rekan_theme.dart';

/// Dedicated Disability & Accessibility Settings screen accessible from the Profile tab.
/// All toggles apply immediately across the entire app and sync to Supabase + local storage.
class AccessibilitySettingsScreen extends StatefulWidget {
  const AccessibilitySettingsScreen({super.key});

  @override
  State<AccessibilitySettingsScreen> createState() =>
      _AccessibilitySettingsScreenState();
}

class _AccessibilitySettingsScreenState
    extends State<AccessibilitySettingsScreen> {
  late final TextEditingController _noteCtrl;

  @override
  void initState() {
    super.initState();
    _noteCtrl = TextEditingController(
      text: RekanAccessibilityController.instance.settings.customNote,
    );
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _apply(RekanAccessibilitySettings next) async {
    await RekanAccessibilityController.instance.update(next);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: RekanAccessibilityController.instance,
      builder: (context, _) {
        final s = RekanAccessibilityController.instance.settings;

        return Scaffold(
          backgroundColor: RekanPalette.background,
          appBar: AppBar(title: const Text('Pengaturan Disabilitas')),
          body: RekanAuraBackdrop.soft(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
              children: [
                // Header Hero Banner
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
                          color: Colors.white.withValues(alpha: 0.84),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: const BoxDecoration(
                                gradient: RekanPalette.lemonYellowGradient,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.accessibility_new_rounded,
                                color: RekanPalette.deepTealDark,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Mode Disabilitas & Inklusi',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: RekanPalette.deepTealDark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    s.enabled
                                        ? 'Aktif · Tersimpan di profil & Supabase'
                                        : 'Sesuaikan tampilan & komunikasi sesuai kebutuhanmu',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: RekanPalette.deepTeal,
                                    ),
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

                // Master Toggle Card
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: RekanPalette.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: s.enabled
                          ? RekanPalette.deepTeal
                          : RekanPalette.border,
                      width: s.enabled ? 1.8 : 1.1,
                    ),
                    boxShadow: RekanPalette.softShadow,
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: RekanPalette.deepTealDark,
                      activeTrackColor: RekanPalette.acidLime,
                      title: const Text(
                        'Aktifkan Mode Disabilitas',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      subtitle: Text(
                        s.enabled
                            ? 'Pengaturan di bawah sedang diterapkan ke seluruh aplikasi.'
                            : 'Nyalakan untuk mengaktifkan teks besar, kontras tinggi, atau fokus chat teks.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: RekanPalette.muted,
                        ),
                      ),
                      value: s.enabled,
                      onChanged: (v) => _apply(s.copyWith(enabled: v)),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Text Size Selector (Low Vision)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: RekanPalette.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: RekanPalette.border),
                    boxShadow: RekanPalette.softShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.text_fields_rounded,
                            size: 19,
                            color: RekanPalette.deepTeal,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Ukuran Teks (Low Vision)',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children:
                            [
                              (1.0, 'Normal'),
                              (1.2, 'Besar'),
                              (1.35, 'Ekstra'),
                            ].map((opt) {
                              final active =
                                  (s.textScale - opt.$1).abs() < 0.05;
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  child: ChoiceChip(
                                    showCheckmark: false,
                                    label: Center(child: Text(opt.$2)),
                                    selected: active,
                                    selectedColor: RekanPalette.acidLime,
                                    onSelected: (_) => _apply(
                                      s.copyWith(
                                        enabled: true,
                                        textScale: opt.$1,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Feature Toggles Card
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: RekanPalette.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: RekanPalette.border),
                    boxShadow: RekanPalette.softShadow,
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: RekanPalette.deepTealDark,
                          activeTrackColor: RekanPalette.acidLime,
                          secondary: const Icon(
                            Icons.contrast_rounded,
                            color: RekanPalette.deepTeal,
                          ),
                          title: const Text(
                            'Mode Kontras Tinggi',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          subtitle: const Text(
                            'Teks & garis batas lebih tajam untuk low vision atau buta warna.',
                            style: TextStyle(
                              fontSize: 12,
                              color: RekanPalette.muted,
                            ),
                          ),
                          value: s.highContrast,
                          onChanged: (v) => _apply(
                            s.copyWith(
                              enabled: v ? true : s.enabled,
                              highContrast: v,
                            ),
                          ),
                        ),
                        const Divider(color: RekanPalette.border, height: 1),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: RekanPalette.deepTealDark,
                          activeTrackColor: RekanPalette.acidLime,
                          secondary: const Icon(
                            Icons.touch_app_rounded,
                            color: RekanPalette.deepTeal,
                          ),
                          title: const Text(
                            'Tombol Besar & Tanpa Swipe',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          subtitle: const Text(
                            'Kurangi animasi & tampilkan tombol besar Lewati/Chat di tab Jelajah.',
                            style: TextStyle(
                              fontSize: 12,
                              color: RekanPalette.muted,
                            ),
                          ),
                          value: s.reduceMotion,
                          onChanged: (v) => _apply(
                            s.copyWith(
                              enabled: v ? true : s.enabled,
                              reduceMotion: v,
                            ),
                          ),
                        ),
                        const Divider(color: RekanPalette.border, height: 1),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: RekanPalette.deepTealDark,
                          activeTrackColor: RekanPalette.acidLime,
                          secondary: const Icon(
                            Icons.chat_rounded,
                            color: RekanPalette.deepTeal,
                          ),
                          title: const Text(
                            'Fokus Chat Teks (Ramah Tuli)',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          subtitle: const Text(
                            'Tampilkan pengingat diskusi teks & balasan cepat di halaman Chat.',
                            style: TextStyle(
                              fontSize: 12,
                              color: RekanPalette.muted,
                            ),
                          ),
                          value: s.textFirstChat,
                          onChanged: (v) => _apply(
                            s.copyWith(
                              enabled: v ? true : s.enabled,
                              textFirstChat: v,
                            ),
                          ),
                        ),
                        const Divider(color: RekanPalette.border, height: 1),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: RekanPalette.deepTealDark,
                          activeTrackColor: RekanPalette.acidLime,
                          secondary: const Icon(
                            Icons.menu_book_rounded,
                            color: RekanPalette.deepTeal,
                          ),
                          title: const Text(
                            'Mode Baca Nyaman (Disleksia)',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          subtitle: const Text(
                            'Jarak huruf dan antar baris lebih lega agar lebih mudah dibaca.',
                            style: TextStyle(
                              fontSize: 12,
                              color: RekanPalette.muted,
                            ),
                          ),
                          value: s.dyslexiaSpacing,
                          onChanged: (v) => _apply(
                            s.copyWith(
                              enabled: v ? true : s.enabled,
                              dyslexiaSpacing: v,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Personal Accessibility Note Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: RekanPalette.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: RekanPalette.border),
                    boxShadow: RekanPalette.softShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Catatan Kebutuhan Khusus untuk Rekan Tim',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _noteCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          hintText: 'Contoh: Lebih nyaman diskusi lewat teks atau catatan terstruktur',
                        ),
                      ),
                      const SizedBox(height: 12),
                      RekanGradientButton(
                        label: 'Simpan Pengaturan',
                        icon: Icons.check_rounded,
                        height: 46,
                        onPressed: () async {
                          await _apply(
                            s.copyWith(
                              enabled:
                                  s.enabled || _noteCtrl.text.trim().isNotEmpty,
                              customNote: _noteCtrl.text.trim(),
                            ),
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: RekanPalette.ink,
                              content: Text(
                                'Pengaturan disabilitas tersimpan.',
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
