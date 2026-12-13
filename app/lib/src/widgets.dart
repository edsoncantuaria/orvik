import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/app_localizations.dart';
import 'store.dart';
import 'theme.dart';

/// Own components in the Orvik identity: no native-looking controls.
/// Radius 6, 1px border, flat white surfaces, dot + label for every state.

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
  const LanguageButton({super.key, required this.localeCode, required this.label,
      required this.onPick});
  final String localeCode;
  final String label;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final current = languageOptionOf(localeCode);
    return Semantics(
      button: true,
      label: '$label: ${current.name}',
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: () async {
          final code = await showLanguageSelector(context,
              title: label, current: localeCode);
          if (code != null) onPick(code);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: OrvikColors.lineStrong),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            FlagIcon(asset: current.flag),
            const SizedBox(width: 6),
            Text(current.short,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                    letterSpacing: 0.4)),
            const SizedBox(width: 2),
            const Icon(Icons.expand_more, size: 14, color: OrvikColors.inkSoft),
          ]),
        ),
      ),
    );
  }
}

/// Modal proprio com as tres bandeiras; ativo com fundo e check.
Future<String?> showLanguageSelector(BuildContext context,
    {required String title, required String current}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: OrvikColors.surface,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8))),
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
                  title: Text(option.short,
                      style: TextStyle(fontSize: 13,
                          fontWeight: option.code == current
                              ? FontWeight.w600 : FontWeight.w500,
                          letterSpacing: 0.4)),
                  trailing: option.code == current
                      ? const Icon(Icons.check, size: 16)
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
  const OrvikButton({super.key, required this.label, required this.onPressed,
    this.icon, this.filled = true, this.onDark = false, this.danger = false});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool filled, onDark, danger;

  @override
  Widget build(BuildContext context) {
    final bg = danger
        ? OrvikColors.danger
        : filled
            ? OrvikColors.action
            : Colors.transparent;
    final fg = filled
        ? Colors.white
        : OrvikColors.ink;
    return Material(
      color: onPressed == null ? bg.withValues(alpha: 0.45) : bg,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: filled
                ? null
                : Border.all(color: OrvikColors.lineStrong),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 16, color: fg), const SizedBox(width: 6)],
              Flexible(child: Text(label,
                  style: TextStyle(color: fg, fontWeight: FontWeight.w500, fontSize: 13))),
            ]),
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
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: OrvikColors.surface,
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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

/// Status chip: gray surface, 6px semantic dot, plain label.
class StatusStamp extends StatelessWidget {
  const StatusStamp({super.key, required this.status, this.small = false});
  final String status;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, color) = switch (status) {
      'a_caminho' => (l10n.statusOnTheWay, OrvikColors.warn),
      'em_execucao' => (l10n.statusWorking, OrvikColors.action),
      'pausada' => (l10n.statusPaused, OrvikColors.warn),
      'concluida' => (l10n.statusDone, OrvikColors.ok),
      'cancelada' => (l10n.statusCancelled, OrvikColors.danger),
      _ => (l10n.statusScheduled, OrvikColors.inkSoft),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        border: Border.all(color: OrvikColors.line),
        borderRadius: BorderRadius.circular(999),
        color: OrvikColors.surfaceAlt,
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 6, height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(
                color: OrvikColors.ink, fontWeight: FontWeight.w500,
                fontSize: 12)),
      ]),
    );
  }
}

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

void showToast(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Row(children: [
      Icon(error ? Icons.error_outline : Icons.check_circle_outline,
          color: Colors.white, size: 16),
      const SizedBox(width: 10),
      Expanded(child: Text(message, style: const TextStyle(fontFamily: 'Inter', fontSize: 13))),
    ]),
    backgroundColor: error ? OrvikColors.danger : OrvikColors.fieldDeep,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    margin: const EdgeInsets.all(16),
  ));
}

/// One sync badge for every AppBar: pending offline work, tap to sync.
/// Replaces the rail-footer copy (same info in two places).
class SyncBadgeButton extends StatelessWidget {
  const SyncBadgeButton({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    if (state.pendingCount == 0) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return IconButton(
      tooltip: l10n.syncNow,
      icon: Badge(
        label: Text('${state.pendingCount}'),
        child: const Icon(Icons.sync_outlined),
      ),
      onPressed: () async {
        await state.syncNow();
        if (context.mounted) showToast(context, l10n.syncedOk);
      },
    );
  }
}

Future<bool> showConfirm(BuildContext context,
    {required String title, required String body, required String confirmLabel}) async {
  final l10n = AppLocalizations.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      backgroundColor: OrvikColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Text(body, style: const TextStyle(fontSize: 13, color: OrvikColors.inkSoft)),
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

/// Own selector sheet (no native dropdown look).
Future<T?> showSelector<T>(BuildContext context,
    {required String title, required List<(T, String, IconData?)> options}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: OrvikColors.surface,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8))),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
        child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ...options.map((option) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: option.$3 == null ? null : Icon(option.$3, size: 16, color: OrvikColors.inkSoft),
                title: Text(option.$2, style: const TextStyle(fontSize: 13)),
                onTap: () => Navigator.pop(ctx, option.$1),
              )),
        ]),
      ),
    ),
  );
}

/// Own photo source sheet: camera or gallery, in the product identity.
Future<XFile?> pickPhoto(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final source = await showSelector<ImageSource>(context, title: l10n.facadePhoto, options: [
    (ImageSource.camera, l10n.takePhoto, Icons.photo_camera_outlined),
    (ImageSource.gallery, l10n.chooseGallery, Icons.photo_library_outlined),
  ]);
  if (source == null) return null;
  return ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 82);
}

/// Own calendar sheet for picking a day (no native date picker look).
Future<DateTime?> pickDay(BuildContext context, DateTime initial) async {
  var month = DateTime(initial.year, initial.month);
  return showModalBottomSheet<DateTime>(
    context: context,
    backgroundColor: OrvikColors.surface,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8))),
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
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => setState(
                      () => month = DateTime(month.year, month.month - 1))),
              Text('${month.month.toString().padLeft(2, '0')}/${month.year}',
                  style: tabular.copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
              IconButton(
                  icon: const Icon(Icons.chevron_right),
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
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? OrvikColors.action : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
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

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Row(children: [
          Expanded(child: Text(text,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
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
              style: const TextStyle(fontSize: 13, color: OrvikColors.inkSoft)),
          if (action != null) ...[const SizedBox(height: 18), action!],
        ]),
      );
}
