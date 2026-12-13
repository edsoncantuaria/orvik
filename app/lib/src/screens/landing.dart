import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth.dart';

/// Landing on the deep olive field. The metaphor is the day route itself:
/// a vertical line of stops with job-sheet stamps, full width, no hero
/// split and no card grid.
class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Scaffold(
      backgroundColor: OrvikColors.field,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: wide ? 48 : 22, vertical: 26),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                          color: OrvikColors.lime, borderRadius: BorderRadius.circular(7)),
                      child: const Icon(Icons.route_outlined,
                          color: OrvikColors.fieldDeep, size: 24),
                    ),
                    const SizedBox(width: 12),
                    const Text('Orvik',
                        style: TextStyle(color: OrvikColors.cream, fontSize: 26,
                            fontWeight: FontWeight.w700, letterSpacing: 0.2)),
                    const Spacer(),
                    _LanguageMenu(state: state),
                  ]),
                  SizedBox(height: wide ? 64 : 40),
                  Text(l10n.tagline.toUpperCase(),
                      style: const TextStyle(color: OrvikColors.lime, fontSize: 13,
                          fontWeight: FontWeight.w700, letterSpacing: 1.6)),
                  const SizedBox(height: 16),
                  Text(l10n.landingTitle,
                      style: TextStyle(color: OrvikColors.cream,
                          fontSize: wide ? 58 : 40, height: 1.04,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 18),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Text(l10n.landingBody,
                        style: const TextStyle(color: Color(0xFFD8E4C4),
                            fontSize: 18, height: 1.45)),
                  ),
                  const SizedBox(height: 30),
                  Wrap(spacing: 12, runSpacing: 12, children: [
                    OrvikButton(
                      label: l10n.startNow, icon: Icons.route_outlined, onDark: true,
                      onPressed: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => AuthScreen(state: state, register: true))),
                    ),
                    OrvikButton(
                      label: l10n.iHaveAccount, filled: false, onDark: true,
                      onPressed: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => AuthScreen(state: state, register: false))),
                    ),
                  ]),
                  SizedBox(height: wide ? 64 : 44),
                  _RouteSheet(l10n: l10n),
                  const SizedBox(height: 14),
                  Text(l10n.demoNote,
                      style: const TextStyle(color: Color(0xFFB9CBA0), fontSize: 13)),
                  SizedBox(height: wide ? 56 : 36),
                  _FeatureRows(l10n: l10n, wide: wide),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageMenu extends StatelessWidget {
  const _LanguageMenu({required this.state});
  final AppState state;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(7),
      onTap: () async {
        final code = await showSelector<String>(context, title: l10n.language, options: [
          ('pt', 'Português (Brasil)', Icons.language_outlined),
          ('en', 'English', Icons.language_outlined),
          ('es', 'Español', Icons.language_outlined),
        ]);
        if (code != null) await state.setLocale(code);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
            border: Border.all(color: OrvikColors.fieldSoft),
            borderRadius: BorderRadius.circular(7)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.language_outlined, color: OrvikColors.cream, size: 18),
          const SizedBox(width: 7),
          Text(state.localeCode.toUpperCase(),
              style: const TextStyle(color: OrvikColors.cream, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}

class _RouteSheet extends StatelessWidget {
  const _RouteSheet({required this.l10n});
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final stops = [
      ('08:00', 'Padaria Trigo Real', 'concluida'),
      ('10:30', 'Condomínio Vista Alegre', 'a_caminho'),
      ('13:00', 'Mercado Bom Preço', 'agendada'),
      ('15:30', 'Clínica Vida Plena', 'agendada'),
    ];
    return Container(
      decoration: BoxDecoration(
        color: OrvikColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: OrvikColors.fieldDeep),
      ),
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.route_outlined, color: OrvikColors.action),
          const SizedBox(width: 9),
          Expanded(child: Text(l10n.landingRoute,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
        ]),
        const SizedBox(height: 6),
        ...stops.indexed.map((entry) {
          final (i, stop) = entry;
          return IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(
                width: 34,
                child: Column(children: [
                  Container(
                    width: 26, height: 26, alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == 1 ? OrvikColors.action : OrvikColors.surfaceAlt,
                      shape: BoxShape.circle,
                      border: Border.all(color: OrvikColors.line),
                    ),
                    child: Text('${i + 1}',
                        style: tabular.copyWith(
                            fontWeight: FontWeight.w700, fontSize: 13,
                            color: i == 1 ? Colors.white : OrvikColors.ink)),
                  ),
                  if (i < stops.length - 1)
                    Expanded(child: Container(width: 2, color: OrvikColors.line)),
                ]),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 18, top: 2),
                  child: Row(children: [
                    Text(stop.$1,
                        style: tabular.copyWith(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(width: 14),
                    Expanded(child: Text(stop.$2,
                        style: const TextStyle(fontSize: 16), maxLines: 2)),
                    StatusStamp(status: stop.$3, small: true),
                  ]),
                ),
              ),
            ]),
          );
        }),
      ]),
    );
  }
}

class _FeatureRows extends StatelessWidget {
  const _FeatureRows({required this.l10n, required this.wide});
  final AppLocalizations l10n;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final rows = [
      (Icons.cloud_off_outlined, l10n.sync, l10n.savedOffline),
      (Icons.fact_check_outlined, l10n.checklist, l10n.photosBefore),
      (Icons.draw_outlined, l10n.signature, l10n.signHere),
      (Icons.payments_outlined, l10n.billing, l10n.installments),
    ];
    final children = rows.map((row) => Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: OrvikColors.fieldSoft))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(row.$1, color: OrvikColors.lime, size: 24),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(row.$2, style: const TextStyle(
                  color: OrvikColors.cream, fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text(row.$3, style: const TextStyle(color: Color(0xFFC9D8B2), fontSize: 15)),
            ])),
          ]),
        )).toList();
    if (!wide) return Column(children: children);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Column(children: [children[0], children[1]])),
      const SizedBox(width: 40),
      Expanded(child: Column(children: [children[2], children[3]])),
    ]);
  }
}
