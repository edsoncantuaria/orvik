import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth.dart';

/// Landing "quadro de despacho": charcoal field with the interactive
/// proof as the single protagonist — the actual domain rule played step
/// by step: sheet, checklist, photos, finish offline, sync once, charge,
/// receipt — closed by a slim strip with the three offline rules. One
/// primary CTA per screen; reduced motion swaps states directly.
class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OrvikColors.band,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _BrandBand(state: state),
            _HeroSection(state: state),
            _ProofSection(),
            _ClosingBand(state: state),
          ],
        ),
      ),
    );
  }
}

/// Faixa estrutural no topo: marca + idioma sobre carvao.
class _BrandBand extends StatelessWidget {
  const _BrandBand({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: const BoxDecoration(
        color: OrvikColors.bandDeep,
        border: Border(bottom: BorderSide(color: OrvikColors.bandLine)),
      ),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              child: Row(
                children: [
                  const OrvikLogoMark(onDark: true, size: 28),
                  const SizedBox(width: 12),
                  const Text(
                    'Orvik',
                    style: TextStyle(
                      color: OrvikColors.onBand,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const Spacer(),
                  LanguageButton(
                    localeCode: state.localeCode,
                    label: l10n.language,
                    onDark: true,
                    onPick: (code) => state.setLocale(code),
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

/// Primeira dobra: manchete Heebo 600 sobre carvao, uma linha de apoio,
/// um CTA primario laranja (verbo+objeto) e acesso secundario.
class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            wide ? 48 : 22,
            wide ? 72 : 48,
            wide ? 48 : 22,
            wide ? 44 : 32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.tagline.toUpperCase(),
                style: const TextStyle(
                  color: OrvikColors.actionMark,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 780),
                child: Text(
                  l10n.landingTitle,
                  style: TextStyle(
                    color: OrvikColors.onBand,
                    fontSize: wide ? 52 : 32,
                    height: 1.08,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Text(
                  l10n.landingSupport,
                  style: TextStyle(
                    color: OrvikColors.onBandSoft,
                    fontSize: wide ? 16 : 15,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OrvikButton(
                    label: l10n.startNow,
                    icon: Icons.route_outlined,
                    large: true,
                    onDark: true,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AuthScreen(state: state, register: true),
                      ),
                    ),
                  ),
                  OrvikButton(
                    label: l10n.iHaveAccount,
                    filled: false,
                    onDark: true,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AuthScreen(state: state, register: false),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Faixa enxuta junto a prova com os tres pontos de beneficio offline:
/// sem sinal / conflito visivel / sincroniza uma vez. Icone + texto em
/// linha unica no largo, empilhada no estreito; sem cartoes, sem destaque
/// que compita com a prova.
class _RulesStrip extends StatelessWidget {
  const _RulesStrip();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final rules = [
      (Icons.cloud_off_outlined, l10n.ruleOffline),
      (Icons.warning_amber_outlined, l10n.ruleConflict),
      (Icons.sync_outlined, l10n.ruleSync),
    ];
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: OrvikColors.bandLine)),
      ),
      padding: EdgeInsets.only(top: wide ? 22 : 18),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, rule) in rules.indexed) ...[
                  if (i > 0) const SizedBox(width: 30),
                  Expanded(
                    child: _RuleRow(icon: rule.$1, text: rule.$2),
                  ),
                ],
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, rule) in rules.indexed)
                  Padding(
                    padding: EdgeInsets.only(bottom: i == rules.length - 1 ? 0 : 12),
                    child: _RuleRow(icon: rule.$1, text: rule.$2),
                  ),
              ],
            ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 17, color: OrvikColors.actionMark),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(
            color: OrvikColors.onBand,
            fontSize: 13.5,
            height: 1.45,
          ),
        ),
      ),
    ]);
  }
}

/// Prova interativa com a regra real do dominio: abrir ficha, checklist,
/// fotos, concluir sem sinal (fila 1), sincronizar uma vez, cobrar,
/// recibo. Dados ficticios; reduced-motion troca direto.
class _ProofSection extends StatefulWidget {
  @override
  State<_ProofSection> createState() => _ProofSectionState();
}

class _ProofSectionState extends State<_ProofSection> {
  int _step = 0; // 0..7 conforme as etapas da prova
  static const _last = 7;

  void _advance() => setState(() => _step = (_step + 1).clamp(0, _last));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final steps = [
      l10n.proofStepOpen,
      l10n.checklist,
      l10n.proofStepPhoto,
      l10n.proofStepOffline,
      l10n.syncNow,
      l10n.proofStepCharge,
      l10n.receipt,
    ];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            wide ? 48 : 22,
            wide ? 52 : 36,
            wide ? 48 : 22,
            wide ? 56 : 44,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.proofTitle,
                style: TextStyle(
                  color: OrvikColors.onBand,
                  fontSize: wide ? 30 : 22,
                  height: 1.15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.demoNote,
                style: const TextStyle(
                    color: OrvikColors.onBandSoft, fontSize: 13),
              ),
              const SizedBox(height: 24),
              _ProofCard(
                step: _step,
                steps: steps,
                onAdvance: _step < _last ? _advance : null,
                onRestart: _step > 0 ? () => setState(() => _step = 0) : null,
              ),
              const SizedBox(height: 26),
              const _RulesStrip(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProofCard extends StatelessWidget {
  const _ProofCard({
    required this.step,
    required this.steps,
    required this.onAdvance,
    required this.onRestart,
  });
  final int step;
  final List<String> steps;
  final VoidCallback? onAdvance;
  final VoidCallback? onRestart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final checks = [l10n.demoCheck1, l10n.demoCheck2, l10n.demoCheck3];
    final status = switch (step) {
      0 => 'agendada',
      1 || 2 => 'a_caminho',
      >= 3 && <= 5 => step == 5 ? 'concluida' : 'em_execucao',
      _ => 'concluida',
    };
    final nextLabel = step < steps.length
        ? steps[step]
        : steps.last;
    return Container(
      decoration: BoxDecoration(
        color: OrvikColors.bandDeep,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: OrvikColors.bandLine),
      ),
      padding: EdgeInsets.all(wide ? 24 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Faixa de progresso do dia: 4 paradas, a segunda é a prova.
          Row(children: [
            for (final (i, _) in [0, 1, 2, 3].indexed) ...[
              if (i > 0)
                Expanded(
                  child: Container(
                    height: 2,
                    color: i == 1 && step >= 5
                        ? OrvikColors.ok
                        : OrvikColors.bandLine,
                  ),
                ),
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == 0 || (i == 1 && step >= 5)
                      ? OrvikColors.ok.withValues(alpha: 0.25)
                      : i == 1
                          ? OrvikColors.action
                          : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: i == 1
                        ? OrvikColors.action
                        : OrvikColors.bandLine,
                  ),
                ),
                child: Text('${i + 1}',
                    style: tabular.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: i == 1 && step < 5
                          ? Colors.white
                          : OrvikColors.onBandSoft,
                    )),
              ),
            ],
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                l10n.proofDayBar,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 13, color: OrvikColors.onBandSoft),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          // A ficha da prova sobre o carvao.
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: OrvikColors.surface,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: OrvikColors.lineStrong),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Flexible(
                    child: Text('09:00 · OS-0000',
                        overflow: TextOverflow.ellipsis,
                        style: tabular.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: OrvikColors.inkSoft,
                        )),
                  ),
                  const Spacer(),
                  StatusChip(status: status, small: true),
                ]),
                const SizedBox(height: 8),
                Text(
                  l10n.demoStop2Service,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                ...checks.indexed.map((entry) {
                  final (i, check) = entry;
                  final done = step >= 2 || (step >= 1 && i == 0);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(children: [
                      AnimatedContainer(
                        duration: reducedMotion(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 160),
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: done
                              ? OrvikColors.action
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(
                            color: done
                                ? OrvikColors.action
                                : OrvikColors.lineStrong,
                            width: 1.4,
                          ),
                        ),
                        child: done
                            ? const Icon(Icons.check,
                                size: 15, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(check,
                            style: TextStyle(
                                fontSize: 14,
                                color: done
                                    ? OrvikColors.inkSoft
                                    : OrvikColors.ink)),
                      ),
                    ]),
                  );
                }),
                const SizedBox(height: 6),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  if (step >= 3) _ProofTag(icon: Icons.photo_camera_outlined, label: l10n.demoPhotoTag),
                  if (step >= 3) _ProofTag(icon: Icons.draw_outlined, label: l10n.demoSignedTag),
                  if (step >= 4) _ProofTag(icon: Icons.inventory_2_outlined, label: l10n.demoPartsTag),
                  if (step >= 6) _ProofTag(icon: Icons.payments_outlined, label: l10n.demoChargeTag),
                ]),
                if (step >= 4) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: (step >= 5 ? OrvikColors.ok : OrvikColors.warn)
                          .withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: step >= 5 ? OrvikColors.ok : OrvikColors.warn,
                      ),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(
                        step >= 5 ? Icons.sync : Icons.cloud_off_outlined,
                        size: 15,
                        color: step >= 5 ? OrvikColors.ok : OrvikColors.warn,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          step >= 5
                              ? l10n.syncedProofLabel
                              : l10n.offlineProofLabel,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: step >= 5
                                ? OrvikColors.ok
                                : OrvikColors.warn,
                          ),
                        ),
                      ),
                      if (step == 4)
                        Text('1',
                            style: tabular.copyWith(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: OrvikColors.warn,
                            )),
                    ]),
                  ),
                ],
                if (step >= 7) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: OrvikColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: OrvikColors.line),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.receipt_long_outlined,
                          size: 15, color: OrvikColors.ok),
                      const SizedBox(width: 8),
                      Text('REC-ORVK-0000',
                          style: tabular.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          )),
                      const SizedBox(width: 8),
                      Text(l10n.proofReceiptPaid,
                          style: const TextStyle(
                              fontSize: 13.5, color: OrvikColors.inkSoft)),
                    ]),
                  ),
                ],
              ]),
          ),
          const SizedBox(height: 16),
          Wrap(spacing: 12, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center,
              children: [
            if (onAdvance != null)
              OrvikButton(
                label: nextLabel,
                icon: Icons.arrow_forward,
                onDark: true,
                large: true,
                onPressed: onAdvance,
              ),
            if (onRestart != null)
              OrvikButton(
                label: l10n.proofRestart,
                filled: false,
                onDark: true,
                onPressed: onRestart,
              ),
            if (step >= _ProofSectionState._last)
              Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.check_circle_outline,
                    size: 16, color: OrvikColors.ok),
                const SizedBox(width: 8),
                Text(l10n.proofDone,
                    style: const TextStyle(
                        fontSize: 13, color: OrvikColors.onBandSoft)),
              ]),
          ]),
        ],
      ),
    );
  }
}

class _ProofTag extends StatelessWidget {
  const _ProofTag({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: OrvikColors.surfaceAlt,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: OrvikColors.line),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: OrvikColors.inkSoft),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(fontSize: 12.5, color: OrvikColors.inkSoft)),
      ]),
    );
  }
}

/// Fecho: marca + CTA primario, sem novas promessas.
class _ClosingBand extends StatelessWidget {
  const _ClosingBand({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Container(
      decoration: const BoxDecoration(
        color: OrvikColors.bandDeep,
        border: Border(top: BorderSide(color: OrvikColors.bandLine)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                wide ? 48 : 22, 36, wide ? 48 : 22, 28,
              ),
              child: Column(
                children: [
                  const OrvikLogoMark(onDark: true, size: 34),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      OrvikButton(
                        label: l10n.startNow,
                        icon: Icons.route_outlined,
                        large: true,
                        onDark: true,
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AuthScreen(state: state, register: true),
                          ),
                        ),
                      ),
                      OrvikButton(
                        label: l10n.iHaveAccount,
                        filled: false,
                        onDark: true,
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AuthScreen(state: state, register: false),
                          ),
                        ),
                      ),
                    ],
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
