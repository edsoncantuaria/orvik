import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../time_picker.dart';
import '../widgets.dart';

/// New job sheet form, shared by route and board. Technician and
/// equipment come from the team and from the client's own equipment.
Future<void> showNewOrder(BuildContext context, AppState state) async {
  final l10n = AppLocalizations.of(context);
  final title = TextEditingController();
  final description = TextEditingController();
  var time = '08:00';
  Client? client = state.clients.firstOrNull;
  Equipment? equipment;
  User? technician;
  List<Equipment> clientEquipments = [];
  var date = DateTime.now();
  var priority = 'normal';

  Future<void> loadEquipments(StateSetter setState) async {
    if (client == null) return;
    try {
      final res = await state.api.get('/api/equipments?clientId=${client!.id}');
      equipment = null;
      clientEquipments = ((res['equipments'] as List?) ?? [])
          .map((e) => Equipment.fromJson(e as Json)).toList();
      setState(() {});
    } on Exception {
      setState(() {});
    }
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: OrvikColors.surface,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(6))),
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
              PickerRow(
                label: l10n.client,
                value: client?.name ?? l10n.select,
                onTap: () async {
                  final picked = await showSelector<Client>(ctx, title: l10n.clients,
                      options: state.clients.map((c) =>
                          (c, c.name, Icons.storefront_outlined)).toList());
                  if (picked != null) {
                    setState(() => client = picked);
                    await loadEquipments(setState);
                  }
                },
              ),
              if (clientEquipments.isNotEmpty)
                PickerRow(
                  label: l10n.equipment,
                  value: equipment?.name ?? l10n.none,
                  onTap: () async {
                    final picked = await showSelector<Equipment?>(
                        ctx, title: l10n.equipment,
                        options: [
                          ...clientEquipments.map((e) =>
                              (e, e.name, Icons.precision_manufacturing_outlined)),
                          (null, l10n.none, Icons.block_outlined),
                        ]);
                    if (picked != null || true) setState(() => equipment = picked);
                  },
                ),
              Row(children: [
                Expanded(child: PickerRow(
                  label: l10n.scheduledDate,
                  value: '${date.day.toString().padLeft(2, '0')}/'
                      '${date.month.toString().padLeft(2, '0')}/${date.year}',
                  onTap: () async {
                    final picked = await pickDay(ctx, date);
                    if (picked != null) setState(() => date = picked);
                  },
                )),
                const SizedBox(width: 14),
                Expanded(child: PickerRow(
                  label: l10n.scheduledTime,
                  value: time,
                  onTap: () async {
                    final picked = await pickTime(ctx, time);
                    if (picked != null) setState(() => time = picked);
                  },
                )),
              ]),
              PickerRow(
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
              if (state.user?.isManager == true && state.team.isNotEmpty)
                PickerRow(
                  label: l10n.technician,
                  value: technician?.name ?? l10n.unassigned,
                  onTap: () async {
                    final picked = await showSelector<User?>(ctx, title: l10n.technician,
                        options: [
                          ...state.team.where((u) => !u.isManager).map((u) =>
                              (u, u.name, Icons.engineering_outlined)),
                          (null, l10n.unassigned, Icons.block_outlined),
                        ]);
                    setState(() => technician = picked);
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
                            'scheduledTime': time,
                            'routeOrder': state.route.length + 1,
                            'checklist': [l10n.photosBefore, l10n.photosAfter],
                            if (equipment != null) 'equipmentId': equipment!.id,
                            if (technician != null) 'technicianId': technician!.id,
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
