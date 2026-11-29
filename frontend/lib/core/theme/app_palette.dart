import 'package:flutter/material.dart';

/// Semantic colours from the design system (light + dark).
/// Access with `context.palette`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bg,
    required this.card,
    required this.ink,
    required this.muted,
    required this.line,
    required this.rust,
    required this.rustDark,
    required this.rustTint,
    required this.ok,
    required this.warn,
    required this.bad,
    required this.blue,
    required this.hero,
  });

  final Color bg, card, ink, muted, line;
  final Color rust, rustDark, rustTint;
  final Color ok, warn, bad, blue, hero;

  static const light = AppPalette(
    bg: Color(0xFFF2F2F7),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF14171A),
    muted: Color(0xFF667085),
    line: Color(0xFFDCDCE1),
    rust: Color(0xFFC2571A),
    rustDark: Color(0xFF8F3E10),
    rustTint: Color(0xFFFCEBDF),
    ok: Color(0xFF17803F),
    warn: Color(0xFFB86E00),
    bad: Color(0xFFCC3427),
    blue: Color(0xFF2563EB),
    hero: Color(0xFF141414),
  );

  static const dark = AppPalette(
    bg: Color(0xFF000000),
    card: Color(0xFF1C1C1E),
    ink: Color(0xFFF1F3F5),
    muted: Color(0xFF98A2B3),
    line: Color(0xFF38383A),
    rust: Color(0xFFC2571A),
    rustDark: Color(0xFF8F3E10),
    rustTint: Color(0xFF3A2316),
    ok: Color(0xFF17803F),
    warn: Color(0xFFB86E00),
    bad: Color(0xFFCC3427),
    blue: Color(0xFF2563EB),
    hero: Color(0xFF141414),
  );

  @override
  AppPalette copyWith({
    Color? bg, Color? card, Color? ink, Color? muted, Color? line,
    Color? rust, Color? rustDark, Color? rustTint,
    Color? ok, Color? warn, Color? bad, Color? blue, Color? hero,
  }) =>
      AppPalette(
        bg: bg ?? this.bg,
        card: card ?? this.card,
        ink: ink ?? this.ink,
        muted: muted ?? this.muted,
        line: line ?? this.line,
        rust: rust ?? this.rust,
        rustDark: rustDark ?? this.rustDark,
        rustTint: rustTint ?? this.rustTint,
        ok: ok ?? this.ok,
        warn: warn ?? this.warn,
        bad: bad ?? this.bad,
        blue: blue ?? this.blue,
        hero: hero ?? this.hero,
      );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      bg: l(bg, other.bg),
      card: l(card, other.card),
      ink: l(ink, other.ink),
      muted: l(muted, other.muted),
      line: l(line, other.line),
      rust: l(rust, other.rust),
      rustDark: l(rustDark, other.rustDark),
      rustTint: l(rustTint, other.rustTint),
      ok: l(ok, other.ok),
      warn: l(warn, other.warn),
      bad: l(bad, other.bad),
      blue: l(blue, other.blue),
      hero: l(hero, other.hero),
    );
  }
}

extension PaletteX on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
