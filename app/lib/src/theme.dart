import 'package:flutter/material.dart';

/// Orvik identity: deep-olive field (#1E4A14 / #122E0B) on the landing and
/// navigation rail, dense warm-neutral app surfaces (#E9EBE2 / #F8F9F4),
/// Barlow self-hosted typography, olive action (#3F6B1A) and contained lime
/// (#B9D96B) for active route stops and primary actions on dark olive.
abstract final class OrvikColors {
  static const field = Color(0xFF1E4A14); // deep-olive dominant field
  static const fieldDeep = Color(0xFF122E0B); // deeper olive structural band
  static const fieldSoft = Color(0xFF2A5E1E); // hover/active on olive
  static const fieldLine = Color(0xFF356A28); // subtle divider on olive
  static const onField = Color(0xFFF4F6EE); // high-contrast light ink on olive
  static const onFieldSoft = Color(0xFFC5D4B8); // AA secondary ink on olive

  static const action = Color(0xFF3F6B1A); // primary olive action on light
  static const actionHover = Color(0xFF2D4F11);
  static const lime = Color(0xFFB9D96B); // contained lime (active stop / CTA on dark)
  static const limeInk = Color(0xFF122E0B); // AA ink on lime

  static const cream = Color(0xFF1B2114); // legacy alias for ink on light
  static const appBg = Color(0xFFE9EBE2); // dense warm-olive neutral canvas
  static const surface = Color(0xFFF8F9F4); // job sheet paper surface
  static const surfaceAlt = Color(0xFFEEF1E6); // recessed surface inside sheet
  static const ink = Color(0xFF1B2114); // primary ink on light
  static const inkSoft = Color(0xFF4E5942); // AA secondary ink on light
  static const line = Color(0xFFD5DACB); // crisp 1px border
  static const lineStrong = Color(0xFFB7C0A8);

  // Domain-derived semantic triad (never generic green/amber/red clones).
  static const ok = Color(0xFF3F6B1A); // ok-oliva
  static const warn = Color(0xFF7A5A08); // aviso-ocre-oliva
  static const danger = Color(0xFFA33B12); // erro-ferrugem
}

ThemeData orvikTheme() {
  const scheme = ColorScheme.light(
    primary: OrvikColors.action,
    onPrimary: Colors.white,
    secondary: OrvikColors.field,
    onSecondary: OrvikColors.onField,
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
    textTheme: base.textTheme
        .apply(
          fontFamily: 'Barlow',
          bodyColor: OrvikColors.ink,
          displayColor: OrvikColors.ink,
        )
        .copyWith(
          bodyMedium: const TextStyle(fontFamily: 'Barlow', fontSize: 14, height: 1.45),
          bodyLarge: const TextStyle(fontFamily: 'Barlow', fontSize: 15, height: 1.45),
          titleMedium: const TextStyle(
            fontFamily: 'Barlow',
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          titleLarge: const TextStyle(
            fontFamily: 'Barlow',
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
    appBarTheme: const AppBarTheme(
      backgroundColor: OrvikColors.surface,
      foregroundColor: OrvikColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'Barlow',
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: OrvikColors.ink,
      ),
      shape: Border(bottom: BorderSide(color: OrvikColors.line)),
    ),
    dividerTheme: const DividerThemeData(color: OrvikColors.line, thickness: 1),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: OrvikColors.fieldDeep,
      indicatorColor: OrvikColors.fieldSoft,
      elevation: 0,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: 'Barlow',
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? OrvikColors.lime
              : OrvikColors.onFieldSoft,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 20,
          color: states.contains(WidgetState.selected)
              ? OrvikColors.lime
              : OrvikColors.onFieldSoft,
        ),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? OrvikColors.action
            : Colors.transparent,
      ),
      side: const BorderSide(color: OrvikColors.lineStrong),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Colors.white
            : OrvikColors.inkSoft,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? OrvikColors.action
            : OrvikColors.surfaceAlt,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(OrvikColors.line),
    ),
  );
}

const tabular = TextStyle(
  fontFamily: 'Barlow',
  fontFeatures: [FontFeature.tabularFigures()],
);

String money(int cents, String locale) {
  final value = (cents / 100).toStringAsFixed(2);
  if (locale.startsWith('en')) return 'R\$ $value';
  return 'R\$ ${value.replaceAll('.', ',')}';
}

bool reducedMotion(BuildContext context) =>
    MediaQuery.maybeOf(context)?.disableAnimations ?? false;
