import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

/// New job sheet form, shared by route and agenda.
Future<void> showNewOrder(BuildContext context, AppState state) async {
  final l10n = AppLocalizations.of(context);
  final title = TextEditingController();
  final description = TextEditingController();
  final time = TextEditingController(text: '08:00');
  Client? client = state.clients.firstOrNull;
  var date = DateTime.now();
  var priority = 'normal';
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: OrvikColors.surface,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8))),
    builder: (ctx) => StatefulBuilder(builder: (ctx, setState) {
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20,
              20 + MediaQuery.viewInsetsOf(ctx).bottom),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n.newOrder,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
              const SizedBox(height: 18),
              OrvikField(label: l10n.orderTitle, controller: title),
              _PickerRow(
                label: l10n.client,
                value: client?.name ?? l10n.select,
                onTap: () async {
                  final picked = await showSelector<Client>(ctx, title: l10n.clients,
                      options: state.clients.map((c) =>
                          (c, c.name, Icons.storefront_outlined)).toList());
                  if (picked != null) setState(() => client = picked);
                },
              ),
              Row(children: [
                Expanded(child: _PickerRow(
                  label: l10n.scheduledDate,
                  value: '${date.day.toString().padLeft(2, '0')}/'
                      '${date.month.toString().padLeft(2, '0')}/${date.year}',
                  onTap: () async {
                    final picked = await pickDay(ctx, date);
                    if (picked != null) setState(() => date = picked);
                  },
                )),
                const SizedBox(width: 14),
                Expanded(child: OrvikField(label: l10n.scheduledTime, controller: time)),
              ]),
              _PickerRow(
                label: l10n.priority, value: priority,
                onTap: () async {
                  final picked = await showSelector<String>(ctx, title: l10n.priority,
                      options: [
                        ('baixa', 'baixa', Icons.arrow_downward_outlined),
                        ('normal', 'normal', Icons.remove_outlined),
                        ('alta', 'alta', Icons.arrow_upward_outlined),
                        ('urgente', 'urgente', Icons.priority_high_outlined),
                      ]);
                  if (picked != null) setState(() => priority = picked);
                },
              ),
              OrvikField(label: l10n.description, controller: description, maxLines: 3),
              SizedBox(
                width: double.infinity,
                child: OrvikButton(
                  label: l10n.save, icon: Icons.route_outlined,
                  onPressed: client == null
                      ? null
                      : () async {
                          await state.api.post('/api/work-orders', {
                            'title': title.text, 'clientId': client!.id,
                            'description': description.text, 'priority': priority,
                            'scheduledDate': date.toIso8601String().substring(0, 10),
                            'scheduledTime': time.text,
                            'routeOrder': state.route.length + 1,
                            'checklist': [l10n.photosBefore, l10n.photosAfter],
                          });
                          await state.refreshAll();
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                ),
              ),
            ]),
          ),
        ),
      );
    }),
  );
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({required this.label, required this.value, required this.onTap});
  final String label, value;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(
            fontWeight: FontWeight.w600, fontSize: 13, color: OrvikColors.inkSoft)),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
            decoration: BoxDecoration(
              color: OrvikColors.surface,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: OrvikColors.line),
            ),
            child: Row(children: [
              Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
              const Icon(Icons.expand_more_outlined, color: OrvikColors.inkSoft),
            ]),
          ),
        ),
      ]),
    );
  }
}
