import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tokens.dart';

/// Exposes BkColors down the tree so widgets read `context.bk` instead of
/// threading colours through every constructor.
class BkTheme extends InheritedWidget {
  const BkTheme({super.key, required this.colors, required super.child});

  final BkColors colors;

  static BkColors of(BuildContext context) {
    final t = context.dependOnInheritedWidgetOfExactType<BkTheme>();
    assert(t != null, 'BkTheme missing from the widget tree');
    return t!.colors;
  }

  @override
  bool updateShouldNotify(BkTheme old) => old.colors != colors;
}

extension BkContext on BuildContext {
  BkColors get bk => BkTheme.of(this);
}

/// Type scale. Inter for everything readable; JetBrains Mono for the small
/// uppercase labels (fares, tags, meta) — the monospace keeps numeric columns
/// aligned and gives the data a deliberate, instrument-panel feel.
class BkType {
  static TextStyle display(Color c) => GoogleFonts.inter(
        fontSize: 30, fontWeight: FontWeight.w700, height: 1.15,
        letterSpacing: -0.8, color: c,
      );

  static TextStyle title(Color c) => GoogleFonts.inter(
        fontSize: 22, fontWeight: FontWeight.w700, height: 1.2,
        letterSpacing: -0.5, color: c,
      );

  static TextStyle heading(Color c) => GoogleFonts.inter(
        fontSize: 17, fontWeight: FontWeight.w600, height: 1.3,
        letterSpacing: -0.2, color: c,
      );

  static TextStyle body(Color c) => GoogleFonts.inter(
        fontSize: 15, fontWeight: FontWeight.w400, height: 1.5, color: c,
      );

  static TextStyle bodyStrong(Color c) => GoogleFonts.inter(
        fontSize: 15, fontWeight: FontWeight.w600, height: 1.4, color: c,
      );

  static TextStyle small(Color c) => GoogleFonts.inter(
        fontSize: 13, fontWeight: FontWeight.w400, height: 1.45, color: c,
      );

  static TextStyle button(Color c) => GoogleFonts.inter(
        fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0.1, color: c,
      );

  /// Uppercase meta labels: "WAIT 2 MIN · 3 SEATS · CO₂ 1.4 KG"
  static TextStyle meta(Color c) => GoogleFonts.jetBrainsMono(
        fontSize: 10.5, fontWeight: FontWeight.w500,
        letterSpacing: 0.6, color: c,
      );

  /// Fares. Monospace so digits never jitter when a price updates.
  static TextStyle fare(Color c) => GoogleFonts.jetBrainsMono(
        fontSize: 17, fontWeight: FontWeight.w500,
        letterSpacing: -0.3, color: c,
      );

  static TextStyle fareLarge(Color c) => GoogleFonts.jetBrainsMono(
        fontSize: 26, fontWeight: FontWeight.w600,
        letterSpacing: -0.6, color: c,
      );
}

ThemeData buildBkTheme(BkColors c, Brightness brightness) {
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: c.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: c.primary,
      brightness: brightness,
      surface: c.surface,
    ),
    splashFactory: InkSparkle.splashFactory,
  );
}
