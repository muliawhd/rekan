import 'package:material_ui/material_ui.dart';

/// Atmospheric Pale Lime (#ECFFB6) · Acid Volt Lime (#D6FB00) · Deep Teal (#00545F)
/// design system for Re:kan paired with the Satoshi geometric typeface.
abstract final class RekanPalette {
  static const String fontFamily = 'Satoshi';

  // Exact signature palette tokens from reference
  static const Color paleLime = Color(0xFFECFFB6); // #ecffb6
  static const Color acidLime = Color(0xFFD6FB00); // #d6fb00
  static const Color deepTeal = Color(0xFF00545F); // #00545f
  static const Color deepTealDark = Color(0xFF003239);
  static const Color deepTealAbyss = Color(0xFF002429);
  static const Color tealMid = Color(0xFF0B6E78);
  static const Color tealSoft = Color(0xFFC5E1E3);
  static const Color tealTint = Color(0xFFEAF5F5);

  // Core surfaces (airy lime-kissed alabaster + pure white cards)
  static const Color background = Color(0xFFF6FCEB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFEEF7DD);
  static const Color border = Color(0xFFD7E8C3);
  static const Color borderStrong = Color(0xFFBBD4B3);

  // Semantic Lemon / Lime tokens mapped directly to #ECFFB6 & #D6FB00
  static const Color lemon = acidLime;
  static const Color lemonVivid = Color(0xFFBCE400);
  static const Color lemonDark = deepTeal;
  static const Color lemonInk = deepTealDark;
  static const Color lemonSoft = paleLime;
  static const Color lemonTint = Color(0xFFF5FFDA);
  static const Color yellowSoft = paleLime;
  static const Color yellowLight = Color(0xFFF2FFC8);
  static const Color yellowTint = Color(0xFFF8FFE4);

  // Accent tokens mapped directly to #00545F Deep Teal
  static const Color blue = deepTeal;
  static const Color blueDark = deepTealDark;
  static const Color blueNavy = deepTealAbyss;
  static const Color blueSoft = tealSoft;
  static const Color blueTint = tealTint;

  // Text & semantics (deep teal-tinted ink for editorial harmony)
  static const Color ink = deepTealDark;
  static const Color inkSecondary = Color(0xFF285258);
  static const Color muted = Color(0xFF54767B);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSoft = Color(0xFFFEF2F2);
  static const Color online = Color(0xFF84CC16);

  // Signature #ECFFB6 -> #D6FB00 -> #00545F Gradients
  static const LinearGradient lemonYellowGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [paleLime, acidLime],
  );

  static const LinearGradient lemonYellowDiagonal = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [paleLime, acidLime, Color(0xFF87D86A)],
  );

  /// Full 3-stop atmospheric palette gradient (#ECFFB6 -> #D6FB00 -> #00545F)
  static const LinearGradient paletteAuraGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.42, 1.0],
    colors: [paleLime, acidLime, deepTeal],
  );

  /// Deep oceanic teal -> vivid lime accent gradient for hero banners & cards
  static const LinearGradient deepTealLimeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.55, 1.0],
    colors: [deepTealDark, deepTeal, Color(0xFF2B8A72)],
  );

  static const LinearGradient lemonWhiteGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.52, 1.0],
    colors: [paleLime, Color(0xFFF6FFE0), Color(0xFFFFFFFF)],
  );

  static const LinearGradient blueSoftGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [deepTealDark, deepTeal],
  );

  // Clean subtle card elevation tinted with Deep Teal
  static const List<BoxShadow> cardShadow = [
    BoxShadow(color: Color(0x1400545F), blurRadius: 18, offset: Offset(0, 8)),
  ];

  static const List<BoxShadow> softShadow = [
    BoxShadow(color: Color(0x0D00545F), blurRadius: 12, offset: Offset(0, 4)),
  ];

  /// Returns an intuitive icon for each skill name from Supabase.
  static IconData iconForSkill(String skillName) {
    final s = skillName.toLowerCase();
    if (s.contains('flutter') || s.contains('mobile') || s.contains('dart')) {
      return Icons.phone_android_rounded;
    }
    if (s.contains('laravel') || s.contains('api') || s.contains('backend')) {
      return Icons.dns_rounded;
    }
    if (s.contains('sql') || s.contains('database') || s.contains('postgres')) {
      return Icons.storage_rounded;
    }
    if (s.contains('ui/ux') || s.contains('figma') || s.contains('desain')) {
      return Icons.palette_outlined;
    }
    if (s.contains('data') || s.contains('python') || s.contains('analisis')) {
      return Icons.analytics_outlined;
    }
    if (s.contains('riset') || s.contains('pkm') || s.contains('tulis')) {
      return Icons.article_outlined;
    }
    if (s.contains('presentasi') || s.contains('pitch')) {
      return Icons.slideshow_rounded;
    }
    if (s.contains('aksesibilitas') || s.contains('inklusi')) {
      return Icons.accessibility_new_rounded;
    }
    return Icons.star_outline_rounded;
  }

  /// Returns an icon matching academic intent.
  static IconData iconForIntent(String intent) => switch (intent) {
    'competition' => Icons.emoji_events_rounded,
    'research' => Icons.science_rounded,
    'both' => Icons.groups_2_rounded,
    _ => Icons.menu_book_rounded,
  };

  static ThemeData get themeData => buildTheme();

  /// Builds standard or high-contrast / dyslexia-friendly theme dynamically.
  static ThemeData buildTheme({
    bool highContrast = false,
    bool dyslexiaSpacing = false,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: highContrast ? Colors.black : deepTeal,
            brightness: Brightness.light,
          ).copyWith(
            primary: highContrast ? Colors.black : deepTeal,
            onPrimary: highContrast ? acidLime : paleLime,
            secondary: acidLime,
            onSecondary: Colors.black,
            surface: surface,
            onSurface: highContrast ? Colors.black : ink,
            onSurfaceVariant: highContrast ? const Color(0xFF1F2937) : muted,
            outline: highContrast ? Colors.black : border,
            error: danger,
            onError: Colors.white,
          ),
      scaffoldBackgroundColor: highContrast ? surface : background,
    );

    final baseText = base.textTheme.apply(
      fontFamily: fontFamily,
      bodyColor: highContrast ? Colors.black : ink,
      displayColor: highContrast ? Colors.black : ink,
    );

    final satoshiText = dyslexiaSpacing
        ? baseText.copyWith(
            bodyLarge: baseText.bodyLarge?.copyWith(
              letterSpacing: 0.7,
              height: 1.6,
            ),
            bodyMedium: baseText.bodyMedium?.copyWith(
              letterSpacing: 0.65,
              height: 1.6,
            ),
            bodySmall: baseText.bodySmall?.copyWith(
              letterSpacing: 0.55,
              height: 1.55,
            ),
            titleMedium: baseText.titleMedium?.copyWith(
              letterSpacing: 0.5,
              height: 1.45,
            ),
            labelLarge: baseText.labelLarge?.copyWith(letterSpacing: 0.5),
          )
        : baseText;

    final borderCol = highContrast ? Colors.black : borderStrong;
    final focusCol = highContrast ? Colors.black : deepTeal;
    final borderW = highContrast ? 2.2 : 1.2;

    return base.copyWith(
      textTheme: satoshiText,
      primaryTextTheme: base.primaryTextTheme.apply(fontFamily: fontFamily),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: highContrast ? Colors.black : ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: highContrast ? Colors.black : ink,
          letterSpacing: dyslexiaSpacing ? 0.5 : -0.3,
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: const StadiumBorder(),
        side: BorderSide(color: borderCol, width: highContrast ? 2.0 : 1.1),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w700,
          letterSpacing: dyslexiaSpacing ? 0.5 : 0,
          color: highContrast ? Colors.black : ink,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 15,
        ),
        hintStyle: TextStyle(
          fontFamily: fontFamily,
          color: highContrast
              ? const Color(0xFF374151)
              : const Color(0xFF7B989C),
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          color: highContrast ? Colors.black : inkSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: borderCol, width: borderW),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: borderCol, width: borderW),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: focusCol,
            width: highContrast ? 2.8 : 1.8,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: danger, width: 1.8),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: danger, width: 2.2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: highContrast ? Colors.black : acidLime,
          foregroundColor: highContrast ? acidLime : deepTealDark,
          disabledBackgroundColor: surfaceSubtle,
          disabledForegroundColor: muted,
          elevation: 0,
          minimumSize: const Size(48, 52),
          shape: const StadiumBorder(),
          textStyle: TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: dyslexiaSpacing ? 0.5 : -0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: highContrast ? Colors.black : deepTeal,
          backgroundColor: surface,
          side: BorderSide(
            color: highContrast ? Colors.black : tealSoft,
            width: highContrast ? 2.2 : 1.3,
          ),
          minimumSize: const Size(48, 48),
          shape: const StadiumBorder(),
          textStyle: TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: dyslexiaSpacing ? 0.5 : -0.2,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: highContrast ? Colors.black : deepTeal,
          textStyle: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w700,
            letterSpacing: dyslexiaSpacing ? 0.4 : 0,
          ),
        ),
      ),
    );
  }
}

/// Atmospheric multi-radial mesh backdrop reproducing the exact
/// `#ECFFB6` · `#D6FB00` · `#00545F` glow gradient from the design reference.
class RekanAuraBackdrop extends StatelessWidget {
  const RekanAuraBackdrop({
    super.key,
    required this.child,
    this.hero = false,
    this.borderRadius,
  });

  /// Full vibrant `#ECFFB6` -> `#D6FB00` -> `#00545F` editorial canvas
  /// (ideal for Splash screen, Hero banners, and Profile headers).
  const RekanAuraBackdrop.hero({
    super.key,
    required this.child,
    this.borderRadius,
  }) : hero = true;

  /// Soft airy light-mode aura canvas for primary pages & cards.
  const RekanAuraBackdrop.soft({
    super.key,
    required this.child,
    this.borderRadius,
  }) : hero = false;

  final Widget child;
  final bool hero;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final content = Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: CustomPaint(painter: _AuraMeshPainter(hero: hero)),
        ),
        child,
      ],
    );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: content);
    }
    return content;
  }
}

class _AuraMeshPainter extends CustomPainter {
  const _AuraMeshPainter({required this.hero});

  final bool hero;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    if (hero) {
      // Base deep oceanic teal -> abyssal bottom
      canvas.drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.45, 0.78, 1.0],
            colors: [
              RekanPalette.paleLime,
              RekanPalette.acidLime,
              RekanPalette.deepTeal,
              RekanPalette.deepTealAbyss,
            ],
          ).createShader(rect),
      );

      // Luminous top-left #ECFFB6 bloom
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.85, -0.9),
            radius: 1.05,
            colors: [
              RekanPalette.paleLime,
              RekanPalette.paleLime.withValues(alpha: 0.0),
            ],
          ).createShader(rect),
      );

      // Electric center-left #D6FB00 volt glow
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.45, -0.18),
            radius: 0.85,
            colors: [
              RekanPalette.acidLime.withValues(alpha: 0.92),
              RekanPalette.acidLime.withValues(alpha: 0.0),
            ],
          ).createShader(rect),
      );

      // Deep #00545F right & lower atmospheric veil
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(0.95, 0.35),
            radius: 1.0,
            colors: [
              RekanPalette.deepTeal.withValues(alpha: 0.94),
              RekanPalette.deepTeal.withValues(alpha: 0.0),
            ],
          ).createShader(rect),
      );

      // Subtle pale-lime bottom-center highlight orb (as in palette reference)
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(0.32, 0.45),
            radius: 0.42,
            colors: [
              RekanPalette.paleLime.withValues(alpha: 0.48),
              RekanPalette.paleLime.withValues(alpha: 0.0),
            ],
          ).createShader(rect),
      );
    } else {
      // Soft light-mode atmospheric backdrop with #ECFFB6 / #D6FB00 / #00545F mist
      canvas.drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: [0.0, 0.45, 1.0],
            colors: [Color(0xFFF4FFD4), Color(0xFFFAFDF4), Color(0xFFEDF6F6)],
          ).createShader(rect),
      );

      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.9, -0.85),
            radius: 0.9,
            colors: [
              RekanPalette.paleLime.withValues(alpha: 0.85),
              RekanPalette.paleLime.withValues(alpha: 0.0),
            ],
          ).createShader(rect),
      );

      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(0.95, -0.55),
            radius: 0.75,
            colors: [
              RekanPalette.acidLime.withValues(alpha: 0.28),
              RekanPalette.acidLime.withValues(alpha: 0.0),
            ],
          ).createShader(rect),
      );

      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(0.9, 0.95),
            radius: 0.95,
            colors: [
              RekanPalette.deepTeal.withValues(alpha: 0.14),
              RekanPalette.deepTeal.withValues(alpha: 0.0),
            ],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AuraMeshPainter oldDelegate) =>
      oldDelegate.hero != hero;
}

/// Reusable `#ECFFB6 -> #D6FB00` pill CTA button with Deep Teal `#00545F` Satoshi label.
class RekanGradientButton extends StatelessWidget {
  const RekanGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.busyLabel,
    this.icon,
    this.height = 52,
    this.dark = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final String? busyLabel;
  final IconData? icon;
  final double height;

  /// Optional Deep Teal (`#00545F`) button with `#ECFFB6` text for dark-accent CTAs.
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final disabled = busy || onPressed == null;
    final fgColor = disabled
        ? RekanPalette.muted
        : (dark ? RekanPalette.paleLime : RekanPalette.deepTealDark);

    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: disabled
            ? null
            : (dark
                  ? RekanPalette.blueSoftGradient
                  : RekanPalette.lemonYellowGradient),
        color: disabled ? RekanPalette.surfaceSubtle : null,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: disabled
              ? RekanPalette.border
              : (dark ? RekanPalette.deepTeal : RekanPalette.lemonVivid),
          width: 1.1,
        ),
        boxShadow: disabled
            ? const []
            : [
                BoxShadow(
                  color: (dark ? RekanPalette.deepTeal : RekanPalette.acidLime)
                      .withValues(alpha: 0.30),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: disabled ? null : onPressed,
          borderRadius: BorderRadius.circular(999),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (busy) ...[
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: fgColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ] else if (icon != null) ...[
                    Icon(icon, size: 18, color: fgColor),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    busy ? (busyLabel ?? label) : label,
                    style: TextStyle(
                      fontFamily: RekanPalette.fontFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                      color: fgColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
