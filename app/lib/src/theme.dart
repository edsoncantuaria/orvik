import 'package:flutter/material.dart';

/// Orvik identity "quadro de despacho": charcoal-blue band (#1E2A32) on the
/// top bar and landing, cold work paper (#EEF1F2/#F7F9FA), ink #17242B and
/// a contained safety orange (#C75109) reserved for the primary action and
/// the next stop. Green only marks done/paid, amber only pause/delay/sync
/// conflict, red only error/cancelled. Heebo self-hosted (OFL), weight cap
/// 600, radius cap 6, no decorative shadow, no rotated stamp.
abstract final class OrvikColors {
  static const band = Color(0xFF1E2A32); // charcoal-blue structural band
  static const bandDeep = Color(0xFF17242B); // pressed/hover on the band
  static const bandLine = Color(0xFF2E3E47); // divider on charcoal
  static const onBand = Color(0xFFEEF1F2); // primary ink on charcoal
  static const onBandSoft = Color(0xFF9DB0BA); // AA secondary ink on charcoal

  static const appBg = Color(0xFFEEF1F2); // cold work paper
  static const surface = Color(0xFFF7F9FA); // job sheet surface
  static const surfaceAlt = Color(0xFFE7EBED); // recessed surface
  static const ink = Color(0xFF17242B); // primary ink on light
  static const inkSoft = Color(0xFF52636D); // AA secondary ink on light
  static const line = Color(0xFFD8DFE2); // crisp 1px border
  static const lineStrong = Color(0xFFB7C3C9);

  static const action = Color(0xFFC75109); // safety orange, primary only
  static const actionHover = Color(0xFFA84207);
  static const actionMark = Color(0xFFE8802F); // orange glyph on charcoal

  // Semantic triad (domain-derived, never decorative).
  static const ok = Color(0xFF1F7A3D); // done / paid only
  static const warn = Color(0xFF9A6A00); // pause / delay / sync conflict only
  static const danger = Color(0xFFB3271F); // error / cancelled only
}

ThemeData orvikTheme() {
  const scheme = ColorScheme.light(
    primary: OrvikColors.action,
    onPrimary: Colors.white,
    secondary: OrvikColors.band,
    onSecondary: OrvikColors.onBand,
    surface: OrvikColors.surface,
    onSurface: OrvikColors.ink,
    error: OrvikColors.danger,
    outline: OrvikColors.line,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Heebo',
    scaffoldBackgroundColor: OrvikColors.appBg,
  );
  return base.copyWith(
    textTheme: base.textTheme
        .apply(
          fontFamily: 'Heebo',
          bodyColor: OrvikColors.ink,
          displayColor: OrvikColors.ink,
        )
        .copyWith(
          bodyMedium: const TextStyle(fontFamily: 'Heebo', fontSize: 14, height: 1.45),
          bodyLarge: const TextStyle(fontFamily: 'Heebo', fontSize: 15, height: 1.45),
          titleMedium: const TextStyle(
            fontFamily: 'Heebo',
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          titleLarge: const TextStyle(
            fontFamily: 'Heebo',
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
    appBarTheme: const AppBarTheme(
      backgroundColor: OrvikColors.band,
      foregroundColor: OrvikColors.onBand,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'Heebo',
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: OrvikColors.onBand,
      ),
      shape: Border(bottom: BorderSide(color: OrvikColors.bandLine)),
    ),
    dividerTheme: const DividerThemeData(color: OrvikColors.line, thickness: 1),
  );
}

const tabular = TextStyle(
  fontFamily: 'Heebo',
  fontFeatures: [FontFeature.tabularFigures()],
);

String money(int cents, String locale) {
  final value = (cents / 100).toStringAsFixed(2);
  if (locale.startsWith('en')) return 'R\$ $value';
  return 'R\$ ${value.replaceAll('.', ',')}';
}

bool reducedMotion(BuildContext context) =>
    MediaQuery.maybeOf(context)?.disableAnimations ?? false;
