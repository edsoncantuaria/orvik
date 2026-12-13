import 'package:flutter/material.dart';

/// Orvik enterprise identity: white/#F7F8FA surfaces, #E3E6EA borders,
/// Inter 13, deep-olive accent (#1E4A14, projeto.json campo) contained
/// to action/focus/active marks. Font stays Inter: projeto.json declares
/// Barlow, but the app was built on Inter; changing the font is a
/// separate decision, recorded, not done in this pass.
/// Token names kept from the previous identity; values are the pattern.
abstract final class OrvikColors {
  static const field = Color(0xFFFFFFFF); // sidebar/landing surface
  static const fieldDeep = Color(0xFF1F2328); // primary neutral
  static const fieldSoft = Color(0xFFEEF0F3); // hover/active surface
  static const action = Color(0xFF1E4A14); // deep-olive accent
  static const actionHover = Color(0xFF122E0B);
  static const lime = Color(0xFFB9D96B); // contained lime (legacy name)
  static const cream = Color(0xFF1A1D21); // ink on light (legacy name)
  static const appBg = Color(0xFFF7F8FA);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceAlt = Color(0xFFF7F8FA);
  static const ink = Color(0xFF1A1D21);
  static const inkSoft = Color(0xFF5F6B7A);
  static const line = Color(0xFFE3E6EA);
  static const lineStrong = Color(0xFFC9D1D9);
  static const ok = Color(0xFF1A7F37);
  static const warn = Color(0xFFB54708);
  static const danger = Color(0xFFB42318);
}

ThemeData orvikTheme() {
  const scheme = ColorScheme.light(
    primary: OrvikColors.action,
    onPrimary: Colors.white,
    secondary: OrvikColors.fieldDeep,
    surface: OrvikColors.surface,
    onSurface: OrvikColors.ink,
    error: OrvikColors.danger,
    outline: OrvikColors.line,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: OrvikColors.appBg,
  );
  return base.copyWith(
    textTheme: base.textTheme
        .apply(
          fontFamily: 'Inter',
          bodyColor: OrvikColors.ink,
          displayColor: OrvikColors.ink,
        )
        .copyWith(
          bodyMedium: const TextStyle(fontSize: 13, height: 1.45),
          bodyLarge: const TextStyle(fontSize: 13, height: 1.45),
          titleMedium: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          titleLarge: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
    appBarTheme: const AppBarTheme(
      backgroundColor: OrvikColors.surface,
      foregroundColor: OrvikColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: OrvikColors.ink,
      ),
      shape: Border(bottom: BorderSide(color: OrvikColors.line)),
    ),
    dividerTheme: const DividerThemeData(color: OrvikColors.line, thickness: 1),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: OrvikColors.surface,
      indicatorColor: OrvikColors.fieldSoft,
      elevation: 0,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w400,
          color: states.contains(WidgetState.selected)
              ? OrvikColors.ink
              : OrvikColors.inkSoft,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 18,
          color: states.contains(WidgetState.selected)
              ? OrvikColors.action
              : OrvikColors.inkSoft,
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
            : OrvikColors.fieldSoft,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(OrvikColors.line),
    ),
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
