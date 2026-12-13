import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth.dart';

/// Neutral landing: white surface, contained route table, thin accent.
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
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                          color: OrvikColors.fieldDeep, borderRadius: BorderRadius.circular(6)),
                      child: const Icon(Icons.route_outlined,
                          color: Colors.white, size: 16),
                    ),
                    const SizedBox(width: 12),
                    const Text('Orvik',
                        style: TextStyle(color: OrvikColors.cream, fontSize: 15,
                            fontWeight: FontWeight.w600, letterSpacing: 0.2)),
                    const Spacer(),
                    _LanguageMenu(state: state),
                  ]),
                  SizedBox(height: wide ? 48 : 32),
                  Text(l10n.tagline.toUpperCase(),
                      style: const TextStyle(color: OrvikColors.inkSoft, fontSize: 11,
                          fontWeight: FontWeight.w600, letterSpacing: 0.8)),
                  const SizedBox(height: 12),
                  Text(l10n.landingTitle,
                      style: TextStyle(color: OrvikColors.cream,
                          fontSize: wide ? 32 : 26, height: 1.15,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Text(l10n.landingBody,
                        style: const TextStyle(color: OrvikColors.inkSoft,
                            fontSize: 15, height: 1.45)),
                  ),
                  const SizedBox(height: 20),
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
                  SizedBox(height: wide ? 40 : 32),
                  _RouteSheet(l10n: l10n),
                  const SizedBox(height: 14),
                  Text(l10n.demoNote,
                      style: const TextStyle(color: OrvikColors.inkSoft, fontSize: 13)),
                  SizedBox(height: wide ? 40 : 32),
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
      borderRadius: BorderRadius.circular(6),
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
            border: Border.all(color: OrvikColors.lineStrong),
            borderRadius: BorderRadius.circular(6)),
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
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: OrvikColors.line),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.route_outlined, size: 16, color: OrvikColors.action),
          const SizedBox(width: 9),
          Expanded(child: Text(l10n.landingRoute,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
        ]),
        const SizedBox(height: 6),
        ...stops.indexed.map((entry) {
          final (i, stop) = entry;
          return IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(
                width: 28,
                child: Column(children: [
                  Container(
                    width: 22, height: 22, alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == 1 ? OrvikColors.action : OrvikColors.surfaceAlt,
                      shape: BoxShape.circle,
                      border: Border.all(color: OrvikColors.line),
                    ),
                    child: Text('${i + 1}',
                        style: tabular.copyWith(
                            fontWeight: FontWeight.w600, fontSize: 13,
                            color: i == 1 ? Colors.white : OrvikColors.ink)),
                  ),
                  if (i < stops.length - 1)
                    Expanded(child: Container(width: 1, color: OrvikColors.line)),
                ]),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12, top: 2),
                  child: Row(children: [
                    Text(stop.$1,
                        style: tabular.copyWith(
                            fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(width: 14),
                    Expanded(child: Text(stop.$2,
                        style: const TextStyle(fontSize: 13), maxLines: 2)),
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
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: OrvikColors.line))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(row.$1, color: OrvikColors.action, size: 18),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(row.$2, style: const TextStyle(
                  color: OrvikColors.cream, fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 3),
              Text(row.$3, style: const TextStyle(color: OrvikColors.inkSoft, fontSize: 13)),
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
