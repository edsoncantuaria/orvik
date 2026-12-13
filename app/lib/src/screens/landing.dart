import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth.dart';

/// The day route IS the page: a deep-olive field with a winding road of
/// numbered stops; the open stop shows its job sheet (light paper over the
/// olive) with the status stamp settling in. Stop 3 proves offline: saved
/// on device, then synced. Advance by tap or by the prev/next controls;
/// the active stop node lights lime. Reduced motion swaps states directly.
class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OrvikColors.field,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _BrandBand(state: state),
            _HeroSection(state: state),
            _RouteSection(),
            _ClosingBand(state: state),
          ],
        ),
      ),
    );
  }
}

/// Deep structural band on top: brand + language over the darker olive.
class _BrandBand extends StatelessWidget {
  const _BrandBand({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final l10n = AppLocalizations.of(context);
    return Container(
      color: OrvikColors.fieldDeep,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 48 : 22,
                vertical: 14,
              ),
              child: Row(
                children: [
                  const OrvikLogoMark(onDark: true),
                  const SizedBox(width: 12),
                  const Text(
                    'Orvik',
                    style: TextStyle(
                      color: OrvikColors.onField,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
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

/// First screen: heavy Barlow display over the olive field, one short
/// support line, one primary verb+object CTA.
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
            wide ? 64 : 44,
            wide ? 48 : 22,
            wide ? 56 : 36,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.tagline.toUpperCase(),
                style: const TextStyle(
                  color: OrvikColors.lime,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.6,
                ),
              ),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Text(
                  l10n.landingTitle,
                  style: TextStyle(
                    color: OrvikColors.onField,
                    fontSize: wide ? 54 : 34,
                    height: 1.06,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.6,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Text(
                  l10n.landingSupport,
                  style: TextStyle(
                    color: OrvikColors.onFieldSoft,
                    fontSize: wide ? 16 : 15,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 26),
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
    );
  }
}

class _RouteSection extends StatefulWidget {
  @override
  State<_RouteSection> createState() => _RouteSectionState();
}

class _RouteSectionState extends State<_RouteSection> {
  int _active = 1; // stop 2 is "a caminho" on load
  bool _offline = true; // stop 3 offline proof state

  void _move(int delta) =>
      setState(() => _active = (_active + delta).clamp(0, 3));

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
            0,
            wide ? 48 : 22,
            wide ? 48 : 36,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.landingRoute,
                      style: TextStyle(
                        color: OrvikColors.onField,
                        fontSize: wide ? 24 : 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Tooltip(
                    message: l10n.landingBody,
                    triggerMode: TooltipTriggerMode.tap,
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.info_outline,
                        size: 18,
                        color: OrvikColors.onFieldSoft,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  _StopNavButton(
                    icon: Icons.chevron_left,
                    tooltip: l10n.prevStop,
                    onTap: _active > 0 ? () => _move(-1) : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      '${_active + 1}/4',
                      style: tabular.copyWith(
                        color: OrvikColors.onField,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  _StopNavButton(
                    icon: Icons.chevron_right,
                    tooltip: l10n.nextStop,
                    onTap: _active < 3 ? () => _move(1) : null,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                l10n.demoNote,
                style: const TextStyle(
                  color: OrvikColors.onFieldSoft,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 18),
              _Road(
                active: _active,
                offlineSynced: !_offline,
                onActivate: (i) => setState(() => _active = i),
                onToggleOffline: () => setState(() => _offline = !_offline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nav chevrons: 44px targets on the olive field, full label in tooltip
/// and semantics.
class _StopNavButton extends StatelessWidget {
  const _StopNavButton({required this.icon, required this.tooltip, this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: onTap == null ? OrvikColors.fieldDeep : OrvikColors.field,
          borderRadius: BorderRadius.circular(6),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: OrvikColors.fieldLine),
              ),
              child: Icon(
                icon,
                size: 22,
                color: onTap == null
                    ? OrvikColors.onFieldSoft
                    : OrvikColors.onField,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The road: numbered stops connected by a dashed winding line; the open
/// stop shows its sheet and its node lights lime.
class _Road extends StatelessWidget {
  const _Road({
    required this.active,
    required this.offlineSynced,
    required this.onActivate,
    required this.onToggleOffline,
  });
  final int active;
  final bool offlineSynced;
  final ValueChanged<int> onActivate;
  final VoidCallback onToggleOffline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stops = [
      ('08:00', 'Padaria Trigo Real', 'concluida', l10n.demoStop1Service),
      ('10:30', 'Condomínio Vista Alegre', 'a_caminho', l10n.demoStop2Service),
      ('13:00', 'Mercado Bom Preço', 'agendada', l10n.demoStop3Service),
      ('15:30', 'Clínica Vida Plena', 'agendada', l10n.demoStop4Service),
    ];
    final reduced = reducedMotion(context);
    return Column(
      children: [
        for (final (i, stop) in stops.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 56,
                  child: Column(
                    children: [
                      _StopNode(
                        number: i + 1,
                        label: l10n.stopLabel(i + 1),
                        state: i == active
                            ? 'active'
                            : i < active
                            ? 'done'
                            : 'scheduled',
                        reduced: reduced,
                      ),
                      if (i < stops.length - 1)
                        Expanded(
                          child: CustomPaint(
                            size: const Size(double.infinity, double.infinity),
                            painter: _RoadPainter(
                              color: i < active
                                  ? OrvikColors.lime
                                  : OrvikColors.fieldLine,
                              sway: i.isEven,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: i == active
                        ? _StopSheet(
                            key: ValueKey('sheet-$i'),
                            time: stop.$1,
                            place: stop.$2,
                            service: stop.$4,
                            status: stop.$3,
                            showOfflineProof: i == 2,
                            offline: i == 2 ? !offlineSynced : false,
                            reduced: reduced,
                            onToggleOffline: i == 2 ? onToggleOffline : null,
                          )
                        : _StopRow(
                            time: stop.$1,
                            place: stop.$2,
                            status: stop.$3,
                            onTap: () => onActivate(i),
                          ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Rounded-square node (radius 8, never a pill): the active stop lights
/// lime and scales slightly; done stops carry the deep olive fill.
class _StopNode extends StatelessWidget {
  const _StopNode({
    required this.number,
    required this.label,
    required this.state,
    required this.reduced,
  });
  final int number;
  final String label;
  final String state;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final active = state == 'active';
    final done = state == 'done';
    return Semantics(
      label: label,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: AnimatedScale(
          duration: reduced ? Duration.zero : const Duration(milliseconds: 220),
          scale: active && !reduced ? 1.08 : 1.0,
          child: AnimatedContainer(
            duration: reduced
                ? Duration.zero
                : const Duration(milliseconds: 220),
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active
                  ? OrvikColors.lime
                  : done
                  ? OrvikColors.fieldSoft
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: active ? OrvikColors.lime : OrvikColors.fieldLine,
                width: 1.25,
              ),
            ),
            child: Text(
              '$number',
              style: tabular.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: active
                    ? OrvikColors.limeInk
                    : done
                    ? OrvikColors.onField
                    : OrvikColors.onFieldSoft,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dashed road segment with a gentle alternating sway (transform-only
/// look, static geometry).
class _RoadPainter extends CustomPainter {
  _RoadPainter({required this.color, required this.sway});
  final Color color;
  final bool sway;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final dx = sway ? 6.0 : -6.0;
    final path = Path()
      ..moveTo(cx, 0)
      ..cubicTo(
        cx + dx,
        size.height * 0.3,
        cx - dx,
        size.height * 0.7,
        cx,
        size.height,
      );
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = color;
    for (final metric in path.computeMetrics(forceClosed: false)) {
      var start = 0.0;
      while (start < metric.length) {
        final end = math.min(start + 7, metric.length);
        canvas.drawPath(metric.extractPath(start, end), stroke);
        start += 13;
      }
    }
  }

  @override
  bool shouldRepaint(_RoadPainter oldDelegate) =>
      color != oldDelegate.color || sway != oldDelegate.sway;
}

/// Compact stop: time, place and a small stamp; tap to open the sheet.
class _StopRow extends StatelessWidget {
  const _StopRow({
    required this.time,
    required this.place,
    required this.status,
    required this.onTap,
  });
  final String time;
  final String place;
  final String status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$time $place',
      child: Material(
        color: OrvikColors.surface.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: OrvikColors.fieldLine),
            ),
            child: Row(
              children: [
                Text(
                  time,
                  style: tabular.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: OrvikColors.inkSoft,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    place,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: OrvikColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                StatusStamp(status: status, small: true, animate: false),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The open stop: light job-sheet paper over the olive, status stamp
/// settling on the corner, checklist, proof tags and the offline strip.
class _StopSheet extends StatelessWidget {
  const _StopSheet({
    super.key,
    required this.time,
    required this.place,
    required this.service,
    required this.status,
    required this.showOfflineProof,
    required this.offline,
    required this.reduced,
    this.onToggleOffline,
  });
  final String time;
  final String place;
  final String service;
  final String status;
  final bool showOfflineProof;
  final bool offline;
  final bool reduced;
  final VoidCallback? onToggleOffline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final checks = [l10n.demoCheck1, l10n.demoCheck2, l10n.demoCheck3];
    final tags = [
      (Icons.photo_camera_outlined, l10n.demoPhotoTag),
      (Icons.draw_outlined, l10n.demoSignedTag),
      (Icons.build_outlined, l10n.demoPartsTag),
      (Icons.payments_outlined, l10n.demoChargeTag),
    ];
    // Stacked header on narrow sheets (mobile 390): the stamp settles
    // under the title; wide sheets keep it on the corner. Screen width
    // instead of LayoutBuilder: the sheet lives inside an IntrinsicHeight,
    // which does not support intrinsic dimensions.
    final narrow = MediaQuery.sizeOf(context).width < 480;
    final header = narrow
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    time,
                    style: tabular.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: OrvikColors.action,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.place_outlined,
                    size: 14,
                    color: OrvikColors.inkSoft,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      place,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: OrvikColors.inkSoft,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                service,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: OrvikColors.ink,
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: StatusStamp(status: status),
              ),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          time,
                          style: tabular.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: OrvikColors.action,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.place_outlined,
                          size: 14,
                          color: OrvikColors.inkSoft,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            place,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: OrvikColors.inkSoft,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      service,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: OrvikColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              StatusStamp(status: status),
            ],
          );
    return Material(
      color: OrvikColors.surface,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: OrvikColors.lineStrong, width: 1.25),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            header,
            const SizedBox(height: 12),
            ...checks.map(
              (check) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_box_outlined,
                      size: 18,
                      color: OrvikColors.action,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        check,
                        style: const TextStyle(
                          fontSize: 14,
                          color: OrvikColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: tags
                  .map(
                    (tag) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: OrvikColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: OrvikColors.line),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(tag.$1, size: 14, color: OrvikColors.inkSoft),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              tag.$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              softWrap: false,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: OrvikColors.inkSoft,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
            if (showOfflineProof) ...[
              const SizedBox(height: 12),
              _OfflineStrip(
                offline: offline,
                reduced: reduced,
                onToggle: onToggleOffline,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Offline proof on the sheet: saved on device, then synced — short
/// labels, reversible, swap is direct under reduced motion.
class _OfflineStrip extends StatelessWidget {
  const _OfflineStrip({
    required this.offline,
    required this.reduced,
    this.onToggle,
  });
  final bool offline;
  final bool reduced;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = Row(
      children: [
        Icon(
          offline ? Icons.cloud_off_outlined : Icons.sync_outlined,
          size: 16,
          color: offline ? OrvikColors.warn : OrvikColors.ok,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            offline ? l10n.offlineProofLabel : l10n.syncedProofLabel,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: OrvikColors.ink,
            ),
          ),
        ),
      ],
    );
    final toggle = TextButton(
      onPressed: onToggle,
      style: TextButton.styleFrom(
        foregroundColor: OrvikColors.action,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 10),
      ),
      child: Text(
        offline ? l10n.simulateSignal : l10n.simulateOffline,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    );
    final child = Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
      decoration: BoxDecoration(
        color: OrvikColors.surfaceAlt,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: offline ? OrvikColors.warn : OrvikColors.ok),
      ),
      // Stacked on narrow screens so the action keeps a 44px target.
      child: MediaQuery.sizeOf(context).width < 480
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label,
                Align(alignment: Alignment.centerLeft, child: toggle),
              ],
            )
          : Row(children: [label, toggle]),
    );
    if (reduced) return child;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.06),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: KeyedSubtree(key: ValueKey(offline), child: child),
    );
  }
}

/// Deep structural band closing the page: the primary CTA again, no new
/// claims.
class _ClosingBand extends StatelessWidget {
  const _ClosingBand({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Container(
      color: OrvikColors.fieldDeep,
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                wide ? 48 : 22,
                36,
                wide ? 48 : 22,
                28,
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
