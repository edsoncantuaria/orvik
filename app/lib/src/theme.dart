import 'package:flutter/material.dart';

/// Orvik identity: deep olive field (hue ~109) on the landing, dense neutral
/// app with olive/lime as contained accent. Radius 6-8, thin borders,
/// tabular numbers, AA contrast, reduced-motion respected by callers.
abstract final class OrvikColors {
  static const field = Color(0xFF1E4A14); // oliva profundo, matiz 109
  static const fieldDeep = Color(0xFF122E0B);
  static const fieldSoft = Color(0xFF2C5A1E);
  static const action = Color(0xFF3F6B1A);
  static const lime = Color(0xFFB9D96B);
  static const cream = Color(0xFFF2F0DF);
  static const appBg = Color(0xFFE9EBE2);
  static const surface = Color(0xFFF8F9F4);
  static const surfaceAlt = Color(0xFFEFF1E6);
  static const ink = Color(0xFF1B2114);
  static const inkSoft = Color(0xFF4E5942);
  static const line = Color(0xFFD3D8C6);
  static const ok = Color(0xFF3F6B1A);
  static const warn = Color(0xFF7A5A08);
  static const danger = Color(0xFFA33B12);
}

ThemeData orvikTheme() {
  const scheme = ColorScheme.light(
    primary: OrvikColors.action,
    onPrimary: Colors.white,
    secondary: OrvikColors.field,
    surface: OrvikColors.surface,
    onSurface: OrvikColors.ink,
    error: OrvikColors.danger,
    outline: OrvikColors.line,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Barlow',
    scaffoldBackgroundColor: OrvikColors.appBg,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: 'Barlow',
      bodyColor: OrvikColors.ink,
      displayColor: OrvikColors.ink,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: OrvikColors.surface,
      foregroundColor: OrvikColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      shape: Border(bottom: BorderSide(color: OrvikColors.line)),
    ),
    dividerTheme: const DividerThemeData(color: OrvikColors.line, thickness: 1),
  );
}

const tabular = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

String money(int cents, String locale) {
  final value = (cents / 100).toStringAsFixed(2);
  if (locale.startsWith('en')) return 'R\$ $value';
  return 'R\$ ${value.replaceAll('.', ',')}';
}

bool reducedMotion(BuildContext context) =>
    MediaQuery.maybeOf(context)?.disableAnimations ?? false;
