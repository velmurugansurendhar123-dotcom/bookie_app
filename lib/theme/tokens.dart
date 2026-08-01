import 'package:flutter/material.dart';

/// BOOKIE design tokens.
/// Green/ivory system. Green is the only accent; amber is reserved
/// strictly for over-budget and surge warnings so it never loses meaning.
class BkColors {
  const BkColors({
    required this.bg,
    required this.surface,
    required this.card,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.line,
    required this.primary,
    required this.primaryDeep,
    required this.primarySoft,
    required this.primaryLine,
    required this.warn,
    required this.warnSoft,
    required this.danger,
    required this.glassTint,
    required this.glassLine,
    required this.shadow,
  });

  final Color bg;
  final Color surface;
  final Color card;
  final Color ink;
  final Color ink2;
  final Color ink3;
  final Color line;
  final Color primary;
  final Color primaryDeep;
  final Color primarySoft;
  final Color primaryLine;
  final Color warn;
  final Color warnSoft;
  final Color danger;
  final Color glassTint;
  final Color glassLine;
  final Color shadow;

  static const light = BkColors(
    bg: Color(0xFFFFFFFF),
    surface: Color(0xFFF3F5F0),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF14211B),
    ink2: Color(0xFF3E5147),
    ink3: Color(0xFF7C8C82),
    line: Color(0xFFD7DED8),
    primary: Color(0xFF1C7C55),
    primaryDeep: Color(0xFF0E3B2C),
    primarySoft: Color(0xFFE4F0E8),
    primaryLine: Color(0xFFC7DCCE),
    warn: Color(0xFFC97A1E),
    warnSoft: Color(0xFFFDF3E4),
    danger: Color(0xFFDC2626),
    glassTint: Color(0xB8FFFFFF),
    glassLine: Color(0x40FFFFFF),
    shadow: Color(0x14000000),
  );

  static const dark = BkColors(
    bg: Color(0xFF0B1220),
    surface: Color(0xFF131C2B),
    card: Color(0xFF131C2B),
    ink: Color(0xFFE8EDF5),
    ink2: Color(0xFF9AA8BC),
    ink3: Color(0xFF66748B),
    line: Color(0xFF20293A),
    primary: Color(0xFF2E9E6E),
    primaryDeep: Color(0xFF7BD0A5),
    primarySoft: Color(0xFF12241C),
    primaryLine: Color(0xFF255140),
    warn: Color(0xFFE0954A),
    warnSoft: Color(0xFF2A2010),
    danger: Color(0xFFF87171),
    glassTint: Color(0xB80F1725),
    glassLine: Color(0x2AFFFFFF),
    shadow: Color(0x40000000),
  );
}

/// Spacing scale. Multiples of 4 keeps vertical rhythm consistent.
class BkSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 28;
  static const double xxxl = 40;
}

class BkRadius {
  static const double chip = 10;
  static const double card = 16;
  static const double panel = 20;
  static const double sheet = 28;
  static const double pill = 999;
}

/// Shared motion values. Every animated surface pulls from here so the
/// whole app moves as one thing rather than each screen inventing its own.
class BkMotion {
  static const Duration fast = Duration(milliseconds: 140);
  static const Duration base = Duration(milliseconds: 240);
  static const Duration slow = Duration(milliseconds: 380);
  static const Curve curve = Curves.easeOutCubic;
  static const Curve spring = Curves.easeOutBack;
}

/// Soft, wide, low-opacity shadows. Tight dark shadows read as cheap.
class BkShadow {
  static List<BoxShadow> card(BkColors c) => [
        BoxShadow(
          color: c.shadow,
          blurRadius: 24,
          offset: const Offset(0, 8),
          spreadRadius: -4,
        ),
      ];

  static List<BoxShadow> lifted(BkColors c) => [
        BoxShadow(
          color: c.shadow,
          blurRadius: 32,
          offset: const Offset(0, 14),
          spreadRadius: -6,
        ),
      ];

  static List<BoxShadow> sheet(BkColors c) => [
        BoxShadow(
          color: c.shadow,
          blurRadius: 40,
          offset: const Offset(0, -8),
          spreadRadius: -8,
        ),
      ];
}
