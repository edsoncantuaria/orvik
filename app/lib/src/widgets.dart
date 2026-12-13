import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/app_localizations.dart';
import 'theme.dart';

/// Own components in the Orvik identity: no native-looking controls.
/// Radius 7, thin border, flat surfaces, icon + label for every state.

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
            ? (onDark ? OrvikColors.lime : OrvikColors.action)
            : Colors.transparent;
    final fg = filled
        ? (onDark ? OrvikColors.fieldDeep : Colors.white)
        : (onDark ? OrvikColors.cream : OrvikColors.field);
    return Material(
      color: onPressed == null ? bg.withValues(alpha: 0.45) : bg,
      borderRadius: BorderRadius.circular(7),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(7),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7),
            border: filled
                ? null
                : Border.all(color: onDark ? OrvikColors.lime : OrvikColors.line),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 19, color: fg), const SizedBox(width: 8)],
              Flexible(child: Text(label,
                  style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 16))),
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
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(
            fontWeight: FontWeight.w600, fontSize: 14, color: OrvikColors.inkSoft)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscure,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: OrvikColors.surface,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(7),
              borderSide: const BorderSide(color: OrvikColors.line)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(7),
              borderSide: const BorderSide(color: OrvikColors.action, width: 2)),
          ),
        ),
      ]),
    );
  }
}

/// Status stamp: rotated outline label, the job-sheet signature element.
class StatusStamp extends StatelessWidget {
  const StatusStamp({super.key, required this.status, this.small = false});
  final String status;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, icon, color) = switch (status) {
      'a_caminho' => (l10n.statusOnTheWay, Icons.directions_car_outlined, OrvikColors.warn),
      'em_execucao' => (l10n.statusWorking, Icons.handyman_outlined, OrvikColors.action),
      'pausada' => (l10n.statusPaused, Icons.pause_circle_outline, OrvikColors.warn),
      'concluida' => (l10n.statusDone, Icons.verified_outlined, OrvikColors.ok),
      'cancelada' => (l10n.statusCancelled, Icons.block_outlined, OrvikColors.danger),
      _ => (l10n.statusScheduled, Icons.event_outlined, OrvikColors.inkSoft),
    };
    return Transform.rotate(
      angle: -0.035,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: small ? 7 : 9, vertical: small ? 3 : 4),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 1.6),
          borderRadius: BorderRadius.circular(4),
          color: OrvikColors.surface.withValues(alpha: 0.85),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: small ? 13 : 15, color: color),
          const SizedBox(width: 5),
          Text(label.toUpperCase(),
              style: TextStyle(color: color, fontWeight: FontWeight.w700,
                  fontSize: small ? 11 : 12, letterSpacing: 0.6)),
        ]),
      ),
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
    final radius = BorderRadius.circular(7);
    if (url.isEmpty) {
      return Container(
        width: size, height: size,
        decoration: BoxDecoration(
            color: OrvikColors.surfaceAlt, borderRadius: radius,
            border: Border.all(color: OrvikColors.line)),
        child: const Icon(Icons.photo_outlined, color: OrvikColors.inkSoft, size: 22),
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
          color: Colors.white, size: 19),
      const SizedBox(width: 10),
      Expanded(child: Text(message, style: const TextStyle(fontFamily: 'Barlow'))),
    ]),
    backgroundColor: error ? OrvikColors.danger : OrvikColors.field,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
    margin: const EdgeInsets.all(16),
  ));
}

Future<bool> showConfirm(BuildContext context,
    {required String title, required String body, required String confirmLabel}) async {
  final l10n = AppLocalizations.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      backgroundColor: OrvikColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Text(body, style: const TextStyle(fontSize: 15, color: OrvikColors.inkSoft)),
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
          Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ...options.map((option) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: option.$3 == null ? null : Icon(option.$3, color: OrvikColors.action),
                title: Text(option.$2, style: const TextStyle(fontSize: 16)),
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
                  style: tabular.copyWith(fontSize: 17, fontWeight: FontWeight.w700)),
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
                  borderRadius: BorderRadius.circular(7),
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? OrvikColors.action : Colors.transparent,
                      borderRadius: BorderRadius.circular(7),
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
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
        child: Row(children: [
          Expanded(child: Text(text,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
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
          Icon(icon, size: 40, color: OrvikColors.inkSoft),
          const SizedBox(height: 14),
          Text(message, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: OrvikColors.inkSoft)),
          if (action != null) ...[const SizedBox(height: 18), action!],
        ]),
      );
}
