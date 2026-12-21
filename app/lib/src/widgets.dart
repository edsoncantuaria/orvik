import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/app_localizations.dart';
import 'store.dart';
import 'theme.dart';

/// Own components in the Orvik dispatch identity: no native-looking
/// controls. Radius cap 6, weight cap 600, safety orange reserved for the
/// primary action and the next stop; status is a straight chip (no stamp).

/// Bandeiras flag-icons 4x3 (lipis, MIT) embutidas como asset:
/// pt-BR=Brasil, EN=EUA, ES=Espanha. Sem emoji e sem rede.
const languageOptions = <({String code, String short, String name, String flag})>[
  (code: 'pt', short: 'PT', name: 'Português', flag: 'assets/flags/br.svg'),
  (code: 'en', short: 'EN', name: 'English', flag: 'assets/flags/us.svg'),
  (code: 'es', short: 'ES', name: 'Español', flag: 'assets/flags/es.svg'),
];

({String code, String short, String name, String flag}) languageOptionOf(String code) =>
    languageOptions.firstWhere((o) => o.code == code,
        orElse: () => languageOptions.first);

/// Brand mark: charcoal badge with the dispatch clipboard glyph in safety
/// orange, readable on the charcoal band and on light surfaces.
class OrvikLogoMark extends StatelessWidget {
  const OrvikLogoMark({super.key, this.size = 30, this.onDark = false});
  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: onDark ? OrvikColors.bandDeep : OrvikColors.band,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: OrvikColors.bandLine),
      ),
      child: Icon(
        Icons.assignment_turned_in_outlined,
        color: OrvikColors.actionMark,
        size: size * 0.58,
      ),
    );
  }
}

class FlagIcon extends StatelessWidget {
  const FlagIcon({super.key, required this.asset});
  final String asset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20, height: 15,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: const Color(0x382A1D21)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: SvgPicture.asset(asset, width: 20, height: 15, fit: BoxFit.cover),
      ),
    );
  }
}

/// Botao compacto bandeira + codigo que abre o modal de idiomas.
class LanguageButton extends StatelessWidget {
  const LanguageButton({
    super.key,
    required this.localeCode,
    required this.label,
    required this.onPick,
    this.onDark = false,
  });
  final String localeCode;
  final String label;
  final ValueChanged<String> onPick;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final current = languageOptionOf(localeCode);
    final fg = onDark ? OrvikColors.onBand : OrvikColors.ink;
    final border = onDark ? OrvikColors.bandLine : OrvikColors.lineStrong;
    return Semantics(
      button: true,
      label: '$label: ${current.name}',
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () async {
            final code = await showLanguageSelector(context,
                title: label, current: localeCode);
            if (code != null) onPick(code);
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: border),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              FlagIcon(asset: current.flag),
              const SizedBox(width: 6),
              Text(current.short,
                  style: TextStyle(
                      color: fg,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5)),
              const SizedBox(width: 2),
              Icon(Icons.expand_more,
                  size: 14,
                  color: onDark ? OrvikColors.onBandSoft : OrvikColors.inkSoft),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Modal proprio com as tres bandeiras; ativa com fundo e check.
Future<String?> showLanguageSelector(BuildContext context,
    {required String title, required String current}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: OrvikColors.surface,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(6))),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
        child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ...languageOptions.map((option) => Semantics(
                button: true,
                selected: option.code == current,
                label: option.name,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6)),
                  tileColor: option.code == current
                      ? OrvikColors.surfaceAlt : null,
                  leading: FlagIcon(asset: option.flag),
                  title: Text('${option.short} · ${option.name}',
                      style: TextStyle(fontSize: 14,
                          fontWeight: option.code == current
                              ? FontWeight.w600 : FontWeight.w400)),
                  trailing: option.code == current
                      ? const Icon(Icons.check, size: 18, color: OrvikColors.action)
                      : null,
                  onTap: () => Navigator.pop(ctx, option.code),
                ),
              )),
        ]),
      ),
    ),
  );
}

class OrvikButton extends StatelessWidget {
  const OrvikButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.filled = true,
    this.onDark = false,
    this.danger = false,
    this.large = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool filled, onDark, danger, large;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final Color? border;
    if (danger) {
      bg = OrvikColors.danger;
      fg = Colors.white;
      border = null;
    } else if (onDark) {
      bg = filled ? OrvikColors.action : Colors.transparent;
      fg = filled ? Colors.white : OrvikColors.onBand;
      border = filled ? null : OrvikColors.bandLine;
    } else {
      bg = filled ? OrvikColors.action : Colors.transparent;
      fg = filled ? Colors.white : OrvikColors.ink;
      border = filled ? null : OrvikColors.lineStrong;
    }

    return Material(
      color: onPressed == null ? bg.withValues(alpha: 0.45) : bg,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(6),
        hoverColor: filled
            ? Colors.white.withValues(alpha: 0.10)
            : OrvikColors.surfaceAlt,
        child: Container(
          constraints: BoxConstraints(minHeight: large ? 50 : 44),
          padding: EdgeInsets.symmetric(
              horizontal: large ? 22 : 15, vertical: large ? 13 : 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: border == null ? null : Border.all(color: border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: large ? 19 : 17, color: fg),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w600,
                    fontSize: large ? 15 : 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OrvikField extends StatelessWidget {
  const OrvikField({super.key, required this.label, required this.controller,
    this.keyboardType, this.obscure = false, this.maxLines = 1, this.hint});
  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final bool obscure;
  final int maxLines;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(
            fontWeight: FontWeight.w500, fontSize: 13, color: OrvikColors.ink)),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscure,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 14),
          cursorColor: OrvikColors.action,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: OrvikColors.surface,
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: OrvikColors.lineStrong)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: OrvikColors.action, width: 1.5)),
          ),
        ),
      ]),
    );
  }
}

/// Campo de busca proprio (borda na identidade, alvo 44px).
class OrvikSearchField extends StatelessWidget {
  const OrvikSearchField({super.key, required this.hint, required this.onChanged});
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      style: const TextStyle(fontSize: 14),
      cursorColor: OrvikColors.action,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search_outlined, size: 18, color: OrvikColors.inkSoft),
        filled: true,
        fillColor: OrvikColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: OrvikColors.lineStrong)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: OrvikColors.action, width: 1.5)),
      ),
    );
  }
}

/// Status chip: reto, faixa de cor a esquerda + ponto + palavra. Nada de
/// carimbo rotacionado; verde so concluida/paga, ambar so pausa/atraso,
/// vermelho so erro/cancelado.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, this.small = false});
  final String status;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, color, icon) = switch (status) {
      'a_caminho' => (l10n.statusOnTheWay, OrvikColors.action,
        Icons.directions_car_outlined),
      'em_execucao' => (l10n.statusWorking, OrvikColors.action,
        Icons.build_outlined),
      'pausada' => (l10n.statusPaused, OrvikColors.warn, Icons.pause_outlined),
      'concluida' => (l10n.statusDone, OrvikColors.ok, Icons.check_outlined),
      'cancelada' => (l10n.statusCancelled, OrvikColors.danger,
        Icons.close_outlined),
      _ => (l10n.statusScheduled, OrvikColors.inkSoft, Icons.schedule_outlined),
    };
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 8 : 10,
        vertical: small ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(4),
        border: Border(
          left: BorderSide(color: color, width: small ? 3 : 3.5),
        ),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: small ? 12 : 14, color: color),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
            fontSize: small ? 11 : 12,
            height: 1.0,
          ),
        ),
      ]),
    );
  }
}

/// Compat: antigos usos do carimbo agora usam o chip reto.
typedef StatusStamp = StatusChip;

class PhotoThumb extends StatelessWidget {
  const PhotoThumb({super.key, required this.url, this.size = 52, this.label});
  final String url;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(6);
    if (url.isEmpty) {
      return Container(
        width: size, height: size,
        decoration: BoxDecoration(
            color: OrvikColors.surfaceAlt, borderRadius: radius,
            border: Border.all(color: OrvikColors.line)),
        child: const Icon(Icons.photo_outlined, color: OrvikColors.inkSoft, size: 18),
      );
    }
    return ClipRRect(
      borderRadius: radius,
      child: Image.network(url, width: size, height: size, fit: BoxFit.cover,
          semanticLabel: label,
          errorBuilder: (_, _, _) => Container(
              width: size, height: size, color: OrvikColors.surfaceAlt,
              child: const Icon(Icons.broken_image_outlined, color: OrvikColors.inkSoft))),
    );
  }
}

/// Toast proprio na identidade: container carvao com acao seguinte,
/// entra por translate+fade (reduced-motion: direto). Nada de SnackBar
/// padrao do Material.
void showToast(BuildContext context, String message,
    {bool error = false, String? nextStep}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (ctx) => _ToastView(
      message: message,
      error: error,
      nextStep: nextStep,
      reduced: reduced,
      onDone: () => entry.remove(),
    ),
  );
  overlay.insert(entry);
}

class _ToastView extends StatefulWidget {
  const _ToastView({
    required this.message,
    required this.error,
    required this.reduced,
    required this.onDone,
    this.nextStep,
  });
  final String message;
  final bool error;
  final String? nextStep;
  final bool reduced;
  final VoidCallback onDone;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    value: widget.reduced ? 1 : 0,
  )..forward();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2800), widget.onDone);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.error ? OrvikColors.danger : OrvikColors.band;
    return Positioned(
      left: 16,
      right: 16,
      bottom: 24 + MediaQuery.paddingOf(context).bottom,
      child: SafeArea(
        top: false,
        child: Center(
          child: FadeTransition(
            opacity: _ctl,
            child: SlideTransition(
              position: Tween(begin: const Offset(0, 0.25), end: Offset.zero)
                  .animate(CurvedAnimation(parent: _ctl, curve: Curves.easeOutCubic)),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 420),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: OrvikColors.bandLine),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(
                        widget.error
                            ? Icons.error_outline
                            : Icons.check_circle_outline,
                        color: widget.error
                            ? Colors.white
                            : OrvikColors.actionMark,
                        size: 17,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(widget.message,
                            style: const TextStyle(
                                color: OrvikColors.onBand, fontSize: 13)),
                      ),
                    ]),
                    if (widget.nextStep != null) ...[
                      const SizedBox(height: 4),
                      Text(widget.nextStep!,
                          style: const TextStyle(
                              color: OrvikColors.onBandSoft, fontSize: 12)),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Um selo de sync para toda barra superior: fila offline pendente,
/// tocar sincroniza. Numeros so aqui, onde sao dados reais.
class SyncBadgeButton extends StatelessWidget {
  const SyncBadgeButton({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    if (state.pendingCount == 0) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return _OwnTooltip(
      message: l10n.syncNow,
      child: Semantics(
        button: true,
        label: '${l10n.syncNow}: ${state.pendingCount}',
        child: InkWell(
          onTap: () async {
            await state.syncNow();
            if (context.mounted) showToast(context, l10n.syncedOk);
          },
          borderRadius: BorderRadius.circular(6),
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: OrvikColors.warn.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: OrvikColors.warn),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.cloud_off_outlined,
                  size: 15, color: OrvikColors.warn),
              const SizedBox(width: 6),
              Text('${state.pendingCount}',
                  style: tabular.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: OrvikColors.warn,
                  )),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Tooltip proprio: carvao, raio 4, sem bolha amarela do Material.
class _OwnTooltip extends StatelessWidget {
  const _OwnTooltip({required this.message, required this.child});
  final String message;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: message,
      triggerMode: TooltipTriggerMode.longPress,
      decoration: const BoxDecoration(
        color: OrvikColors.bandDeep,
        borderRadius: BorderRadius.all(Radius.circular(4)),
        border: Border.fromBorderSide(BorderSide(color: OrvikColors.bandLine)),
      ),
      textStyle: const TextStyle(
          color: OrvikColors.onBand, fontSize: 12, fontFamily: 'Heebo'),
      child: child,
    );
  }
}

/// Checkbox proprio: quadro reto, check laranja desenhado, alvo 44px.
class OrvikCheckbox extends StatelessWidget {
  const OrvikCheckbox({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: value,
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(4),
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: value ? OrvikColors.action : OrvikColors.surface,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: value ? OrvikColors.action : OrvikColors.lineStrong,
                width: 1.5,
              ),
            ),
            child: value
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : null,
          ),
        ),
      ),
    );
  }
}

/// Abas proprias com indicador que desliza (transform apenas;
/// reduced-motion troca direto). Referencia: transitions.dev "tabs
/// sliding", reescrito com tokens do produto.
class OrvikTabs<T> extends StatelessWidget {
  const OrvikTabs({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelect,
  });
  final List<(T, String)> segments;
  final T selected;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    final reduced = reducedMotion(context);
    final activeIndex =
        segments.indexWhere((s) => s.$1 == selected).clamp(0, segments.length - 1);
    return Container(
      height: 42,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: OrvikColors.surfaceAlt,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: OrvikColors.line),
      ),
      child: LayoutBuilder(builder: (context, constraints) {
        final segWidth = (constraints.maxWidth - 6) / segments.length;
        return Stack(children: [
          AnimatedPositioned(
            duration: reduced ? Duration.zero : const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            left: 3 + activeIndex * segWidth,
            width: segWidth,
            top: 3,
            bottom: 3,
            child: Container(
              decoration: BoxDecoration(
                color: OrvikColors.band,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Row(
            children: segments
                .map((s) => Expanded(
                      child: InkWell(
                        onTap: () => onSelect(s.$1),
                        borderRadius: BorderRadius.circular(4),
                        child: Center(
                          child: Text(
                            s.$2,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: s.$1 == selected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: s.$1 == selected
                                  ? OrvikColors.onBand
                                  : OrvikColors.inkSoft,
                            ),
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
        ]);
      }),
    );
  }
}

/// Menu proprio de acoes secundarias: folha inferior na identidade,
/// nunca PopupMenu cru do Material.
Future<T?> showActionSheet<T>(BuildContext context,
    {required String title, required List<(T, String, IconData)> actions}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: OrvikColors.surface,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(6))),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
        child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ...actions.map((a) => ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6)),
                leading: Icon(a.$3, size: 18, color: OrvikColors.inkSoft),
                title: Text(a.$2, style: const TextStyle(fontSize: 14)),
                onTap: () => Navigator.pop(ctx, a.$1),
              )),
        ]),
      ),
    ),
  );
}

/// Spinner proprio: quadro girando com dois lados na cor de acao;
/// nunca o CirculaProgressIndicator cru como unica espera.
class OrvikSpinner extends StatefulWidget {
  const OrvikSpinner({super.key, this.size = 20, this.color});
  final double size;
  final Color? color;

  @override
  State<OrvikSpinner> createState() => _OrvikSpinnerState();
}

class _OrvikSpinnerState extends State<OrvikSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (reducedMotion(context)) {
      return Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          border: Border.all(color: OrvikColors.lineStrong, width: 2),
          borderRadius: BorderRadius.circular(4),
        ),
      );
    }
    return RotationTransition(
      turns: _ctl,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(children: [
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: OrvikColors.line, width: 2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const SizedBox.expand(),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              width: widget.size * 0.4,
              height: 2,
              color: widget.color ?? OrvikColors.action,
            ),
          ),
        ]),
      ),
    );
  }
}

Future<bool> showConfirm(BuildContext context,
    {required String title, required String body, required String confirmLabel}) async {
  final l10n = AppLocalizations.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: const BorderSide(color: OrvikColors.line)),
      backgroundColor: OrvikColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Text(body, style: const TextStyle(fontSize: 14, color: OrvikColors.inkSoft)),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            OrvikButton(label: l10n.cancel, filled: false,
                onPressed: () => Navigator.pop(ctx, false)),
            const SizedBox(width: 10),
            OrvikButton(label: confirmLabel, danger: true,
                onPressed: () => Navigator.pop(ctx, true)),
          ]),
        ]),
      ),
    ),
  );
  return result ?? false;
}

/// Seletor proprio (nunca dropdown nativo).
Future<T?> showSelector<T>(BuildContext context,
    {required String title, required List<(T, String, IconData?)> options}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: OrvikColors.surface,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(6))),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
        child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 380),
            child: SingleChildScrollView(
              child: Column(
                children: options
                    .map((option) => ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                          leading: option.$3 == null
                              ? null
                              : Icon(option.$3, size: 16, color: OrvikColors.inkSoft),
                          title: Text(option.$2, style: const TextStyle(fontSize: 14)),
                          onTap: () => Navigator.pop(ctx, option.$1),
                        ))
                    .toList(),
              ),
            ),
          ),
        ]),
      ),
    ),
  );
}

/// Folha propria de fonte de foto: camera ou galeria.
Future<XFile?> pickPhoto(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final source = await showSelector<ImageSource>(context, title: l10n.facadePhoto, options: [
    (ImageSource.camera, l10n.takePhoto, Icons.photo_camera_outlined),
    (ImageSource.gallery, l10n.chooseGallery, Icons.photo_library_outlined),
  ]);
  if (source == null) return null;
  return ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 82);
}

/// Folha propria de calendario para escolher o dia.
Future<DateTime?> pickDay(BuildContext context, DateTime initial) async {
  var month = DateTime(initial.year, initial.month);
  return showModalBottomSheet<DateTime>(
    context: context,
    backgroundColor: OrvikColors.surface,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(6))),
    builder: (ctx) => StatefulBuilder(builder: (ctx, setState) {
      final first = DateTime(month.year, month.month, 1);
      final days = DateTime(month.year, month.month + 1, 0).day;
      final offset = first.weekday - 1;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              IconButton(
                  icon: const Icon(Icons.chevron_left, color: OrvikColors.ink),
                  onPressed: () => setState(
                      () => month = DateTime(month.year, month.month - 1))),
              Text('${month.month.toString().padLeft(2, '0')}/${month.year}',
                  style: tabular.copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
              IconButton(
                  icon: const Icon(Icons.chevron_right, color: OrvikColors.ink),
                  onPressed: () => setState(
                      () => month = DateTime(month.year, month.month + 1))),
            ]),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7, mainAxisExtent: 44),
              itemCount: offset + days,
              itemBuilder: (_, i) {
                if (i < offset) return const SizedBox.shrink();
                final day = i - offset + 1;
                final date = DateTime(month.year, month.month, day);
                final selected = date.year == initial.year &&
                    date.month == initial.month && date.day == initial.day;
                return InkWell(
                  onTap: () => Navigator.pop(ctx, date),
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? OrvikColors.action : Colors.transparent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text('$day',
                        style: tabular.copyWith(
                            fontWeight: FontWeight.w600,
                            color: selected ? Colors.white : OrvikColors.ink)),
                  ),
                );
              },
            ),
          ]),
        ),
      );
    }),
  );
}

/// Linha seletora propria (data/hora/prioridade/tecnico): abre folha
/// propria, nunca dropdown nativo.
class PickerRow extends StatelessWidget {
  const PickerRow({super.key, required this.label, required this.value, required this.onTap});
  final String label, value;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(
            fontWeight: FontWeight.w500, fontSize: 13, color: OrvikColors.inkSoft)),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: OrvikColors.surface,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: OrvikColors.lineStrong),
            ),
            child: Row(children: [
              Expanded(child: Text(value, style: const TextStyle(fontSize: 13.5))),
              const Icon(Icons.expand_more_outlined, color: OrvikColors.inkSoft),
            ]),
          ),
        ),
      ]),
    );
  }
}

/// Chip de filtro proprio (ex.: estoque baixo): reto, borda na
/// identidade, preenchido com ambar quando o filtro e de atraso.
class OrvikFilterChip extends StatelessWidget {
  const OrvikFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.alertColor = false,
  });
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final bool alertColor;

  @override
  Widget build(BuildContext context) {
    final color = alertColor ? OrvikColors.warn : OrvikColors.band;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: () => onSelected(!selected),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.12) : OrvikColors.surface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: selected ? color : OrvikColors.lineStrong,
            ),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (selected) ...[
              Icon(Icons.check, size: 15, color: color),
              const SizedBox(width: 6),
            ],
            Text(label, style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? color : OrvikColors.inkSoft,
            )),
          ]),
        ),
      ),
    );
  }
}

/// Chip de escolha propria (ex.: papel da pessoa na equipe).
class OrvikChoiceChip extends StatelessWidget {
  const OrvikChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onSelected,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          constraints: const BoxConstraints(minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? OrvikColors.band : OrvikColors.surface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: selected ? OrvikColors.band : OrvikColors.lineStrong,
            ),
          ),
          child: Text(label, style: TextStyle(
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? OrvikColors.onBand : OrvikColors.inkSoft,
          )),
        ),
      ),
    );
  }
}

/// Botao primario fixo de acao (ex.: novo cliente/peca): proprio, no
/// lugar do FloatingActionButton cru do Material. Alvo 52px.
class OrvikFab extends StatelessWidget {
  const OrvikFab({super.key, required this.label, required this.icon, required this.onPressed});
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: onPressed,
      backgroundColor: OrvikColors.action,
      foregroundColor: Colors.white,
      elevation: 0,
      highlightElevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      icon: Icon(icon, size: 19),
      label: Text(label, style: const TextStyle(
          fontWeight: FontWeight.w600, fontSize: 14)),
    );
  }
}

/// Contador com troca suave de digitos (transform/opacity; reduced
/// motion direto). Referencia: transitions.dev "number subtle change"
/// (free, inspecionado), reescrito com tokens do produto.
class OrvikCount extends StatelessWidget {
  const OrvikCount({super.key, required this.value, this.style});
  final int value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: reducedMotion(context) ? Duration.zero : const Duration(milliseconds: 180),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.35), end: Offset.zero)
              .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
          child: child,
        ),
      ),
      child: Text('$value', key: ValueKey(value), style: style),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Row(children: [
          Expanded(child: Text(text,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
          ?trailing,
        ]),
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message, this.action});
  final IconData icon;
  final String message;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 44),
        child: Column(children: [
          Icon(icon, size: 28, color: OrvikColors.inkSoft),
          const SizedBox(height: 14),
          Text(message, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: OrvikColors.inkSoft)),
          if (action != null) ...[const SizedBox(height: 18), action!],
        ]),
      );
}
