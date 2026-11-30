import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Immutable snapshot of all disability & accessibility preferences for Re:kan.
class RekanAccessibilitySettings {
  const RekanAccessibilitySettings({
    this.enabled = false,
    this.textScale = 1.0,
    this.highContrast = false,
    this.reduceMotion = false,
    this.textFirstChat = false,
    this.dyslexiaSpacing = false,
    this.customNote = '',
  });

  final bool enabled;
  final double textScale; // 1.0 (Normal), 1.2 (Besar), 1.35 (Ekstra Besar)
  final bool highContrast;
  final bool reduceMotion;
  final bool textFirstChat;
  final bool dyslexiaSpacing;
  final String customNote;

  bool get hasAnyFeatureActive =>
      enabled &&
      (textScale > 1.01 ||
          highContrast ||
          reduceMotion ||
          textFirstChat ||
          dyslexiaSpacing ||
          customNote.trim().isNotEmpty);

  double get effectiveTextScale => enabled ? textScale : 1.0;
  bool get effectiveHighContrast => enabled && highContrast;
  bool get effectiveReduceMotion => enabled && reduceMotion;
  bool get effectiveTextFirstChat => enabled && textFirstChat;
  bool get effectiveDyslexiaSpacing => enabled && dyslexiaSpacing;

  List<String> get activeLabels {
    if (!enabled) return const [];
    final list = <String>[];
    if (textScale >= 1.3) {
      list.add('Teks Ekstra Besar');
    } else if (textScale > 1.05) {
      list.add('Teks Besar');
    }
    if (highContrast) list.add('Kontras Tinggi');
    if (reduceMotion) list.add('Tombol Besar / Tanpa Swipe');
    if (textFirstChat) list.add('Fokus Chat Teks');
    if (dyslexiaSpacing) list.add('Mode Baca Nyaman');
    return list;
  }

  /// Readable summary stored in `profiles.accessibility_notes` so peers know how to collaborate inclusively.
  String buildNotesSummary() {
    final parts = <String>[...activeLabels];
    if (customNote.trim().isNotEmpty) {
      parts.add(customNote.trim());
    }
    return parts.join(' · ');
  }

  RekanAccessibilitySettings copyWith({
    bool? enabled,
    double? textScale,
    bool? highContrast,
    bool? reduceMotion,
    bool? textFirstChat,
    bool? dyslexiaSpacing,
    String? customNote,
  }) {
    return RekanAccessibilitySettings(
      enabled: enabled ?? this.enabled,
      textScale: textScale ?? this.textScale,
      highContrast: highContrast ?? this.highContrast,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      textFirstChat: textFirstChat ?? this.textFirstChat,
      dyslexiaSpacing: dyslexiaSpacing ?? this.dyslexiaSpacing,
      customNote: customNote ?? this.customNote,
    );
  }

  Map<String, dynamic> toMap() => {
    'enabled': enabled,
    'text_scale': textScale,
    'high_contrast': highContrast,
    'reduce_motion': reduceMotion,
    'text_first_chat': textFirstChat,
    'dyslexia_spacing': dyslexiaSpacing,
    'custom_note': customNote,
  };

  factory RekanAccessibilitySettings.fromMap(Map<String, dynamic>? map) {
    if (map == null || map.isEmpty) return const RekanAccessibilitySettings();
    final rawScale = (map['text_scale'] as num?)?.toDouble() ?? 1.0;
    return RekanAccessibilitySettings(
      enabled: (map['enabled'] as bool?) ?? false,
      textScale: rawScale.clamp(1.0, 1.4),
      highContrast: (map['high_contrast'] as bool?) ?? false,
      reduceMotion: (map['reduce_motion'] as bool?) ?? false,
      textFirstChat: (map['text_first_chat'] as bool?) ?? false,
      dyslexiaSpacing: (map['dyslexia_spacing'] as bool?) ?? false,
      customNote: (map['custom_note'] as String?) ?? '',
    );
  }
}

/// Global reactive controller for Re:kan Disability & Accessibility Mode.
/// Persists locally via FlutterSecureStorage and synchronizes with Supabase profiles.
class RekanAccessibilityController extends ChangeNotifier {
  RekanAccessibilityController._();

  static final RekanAccessibilityController instance =
      RekanAccessibilityController._();

  static const _storageKey = 'rekan_accessibility_settings_v1';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  RekanAccessibilitySettings _settings = const RekanAccessibilitySettings();
  RekanAccessibilitySettings get settings => _settings;

  /// Optional remote saver callback wired by RekanWorkspaceShell when logged in.
  Future<void> Function(RekanAccessibilitySettings settings)? onSyncRemote;

  Future<void> loadLocal() async {
    try {
      final raw = await _storage.read(key: _storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          _settings = RekanAccessibilitySettings.fromMap(decoded);
          notifyListeners();
        }
      }
    } catch (_) {
      // Safe fallback in headless test environments.
    }
  }

  Future<void> _persistLocal(RekanAccessibilitySettings snapshot) async {
    try {
      await _storage.write(
        key: _storageKey,
        value: jsonEncode(snapshot.toMap()),
      );
    } catch (_) {
      // Safe fallback in headless test environments.
    }
  }

  Future<void> update(
    RekanAccessibilitySettings next, {
    bool syncRemote = true,
  }) async {
    _settings = next;
    notifyListeners();
    unawaited(_persistLocal(next));
    if (syncRemote && onSyncRemote != null) {
      try {
        await onSyncRemote!(_settings);
      } catch (_) {}
    }
  }

  /// Hydrates from Supabase profile if remote settings have data; otherwise pushes local registration choices to Supabase.
  Future<void> hydrateFromProfile(Map<String, dynamic>? remoteMap) async {
    if (remoteMap != null && remoteMap.isNotEmpty) {
      final remote = RekanAccessibilitySettings.fromMap(remoteMap);
      await update(remote, syncRemote: false);
    } else if (_settings.enabled && onSyncRemote != null) {
      try {
        await onSyncRemote!(_settings);
      } catch (_) {}
    }
  }

  void resetForTest() {
    _settings = const RekanAccessibilitySettings();
    onSyncRemote = null;
    notifyListeners();
  }
}
