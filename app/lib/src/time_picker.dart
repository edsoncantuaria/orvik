import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'theme.dart';
import 'widgets.dart';

/// Folha propria de horario (HH:MM): grade de horas e de minutos de 5 em 5,
/// alvos de 48px para uso com luva. Devolve null se fechada sem confirmar.
Future<String?> pickTime(BuildContext context, String initial) {
  final parts = initial.split(':');
  var hour = int.tryParse(parts.first) ?? 8;
  var minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
  minute = minute - minute % 5;
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: OrvikColors.surface,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(6))),
    builder: (ctx) => StatefulBuilder(builder: (ctx, setState) {
      String two(int v) => v.toString().padLeft(2, '0');
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${two(hour)}:${two(minute)}',
                style: tabular.copyWith(fontSize: 28, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            _TimeGrid(
              values: List.generate(24, (i) => i),
              selected: hour,
              columns: 8,
              onPick: (v) => setState(() => hour = v),
            ),
            const SizedBox(height: 10),
            _TimeGrid(
              values: List.generate(12, (i) => i * 5),
              selected: minute,
              columns: 6,
              onPick: (v) => setState(() => minute = v),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OrvikButton(
                label: l10n.save,
                icon: Icons.check,
                onPressed: () => Navigator.pop(ctx, '${two(hour)}:${two(minute)}'),
              ),
            ),
          ]),
        ),
      );
    }),
  );
}

class _TimeGrid extends StatelessWidget {
  const _TimeGrid({
    required this.values,
    required this.selected,
    required this.columns,
    required this.onPick,
  });
  final List<int> values;
  final int selected, columns;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: columns,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 4,
      crossAxisSpacing: 4,
      childAspectRatio: 1.15,
      children: [
        for (final v in values)
          Semantics(
            button: true,
            selected: v == selected,
            label: v.toString().padLeft(2, '0'),
            child: InkWell(
              onTap: () => onPick(v),
              borderRadius: BorderRadius.circular(4),
              child: Container(
                alignment: Alignment.center,
                constraints: const BoxConstraints(minHeight: 44),
                decoration: BoxDecoration(
                  color: v == selected ? OrvikColors.action : OrvikColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: ExcludeSemantics(
                  child: Text(v.toString().padLeft(2, '0'),
                      style: tabular.copyWith(
                          fontWeight: FontWeight.w600,
                          color: v == selected ? Colors.white : OrvikColors.ink)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
