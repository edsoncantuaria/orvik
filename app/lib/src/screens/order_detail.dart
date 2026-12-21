import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../time_picker.dart';
import '../widgets.dart';
import 'signature.dart';

/// The job sheet: status chip, checklist, before/after photos, parts,
/// travel/work time, reschedule/cancel and the client signature. The
/// same body renders in the full screen and in the wide inspector.
class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key, required this.state, required this.order});
  final AppState state;
  final WorkOrder order;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${order.code} · ${order.scheduledTime}',
            style: tabular.copyWith(fontWeight: FontWeight.w600)),
        actions: [SyncBadgeButton(state: state), const SizedBox(width: 8)],
      ),
      body: OrderDetailBody(state: state, order: order, inspector: false),
    );
  }
}

class OrderDetailBody extends StatefulWidget {
  const OrderDetailBody({
    super.key,
    required this.state,
    required this.order,
    required this.inspector,
  });
  final AppState state;
  final WorkOrder order;
  final bool inspector;
  @override
  State<OrderDetailBody> createState() => _OrderDetailBodyState();
}

class _OrderDetailBodyState extends State<OrderDetailBody> {
  late WorkOrder _order = widget.order;
  final _travel = TextEditingController();
  final _execution = TextEditingController();
  final _newItem = TextEditingController();

  @override
  void initState() {
    super.initState();
    _travel.text = _order.travelMinutes?.toString() ?? '';
    _execution.text = _order.executionMinutes?.toString() ?? '';
  }

  @override
  void dispose() {
    _travel.dispose(); _execution.dispose(); _newItem.dispose();
    super.dispose();
  }

  Future<void> _setStatus(String status) async {
    final l10n = AppLocalizations.of(context);
    final online = await widget.state.updateOrder(_order, {
      'status': status,
      'travelMinutes': int.tryParse(_travel.text),
      'executionMinutes': int.tryParse(_execution.text),
    });
    if (!mounted) return;
    setState(() => _order = widget.state.route
        .firstWhere((o) => o.id == _order.id, orElse: () => _order));
    showToast(
      context,
      online ? l10n.syncedOk : l10n.savedOffline,
      nextStep: online ? (status == 'concluida' ? l10n.nextStepCharge : null) : l10n.nextStepSignalBack,
    );
  }

  Future<void> _addPhoto(String kind) async {
    final file = await pickPhoto(context);
    if (file == null || !mounted) return;
    try {
      final res = await widget.state.api.uploadPhoto(
          '/api/work-orders/${_order.id}/photos',
          await file.readAsBytes(), file.name, {'kind': kind});
      if (!mounted) return;
      setState(() => _order = WorkOrder.fromJson(res['order'] as Json));
    } on Exception {
      if (mounted) showToast(context, AppLocalizations.of(context).errorGeneric, error: true);
    }
  }

  Future<void> _reschedule() async {
    final l10n = AppLocalizations.of(context);
    var date = DateTime.tryParse(_order.scheduledDate) ?? DateTime.now();
    var time = _order.scheduledTime;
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
            child: Column(mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n.reschedule,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w600)),
              const SizedBox(height: 18),
              PickerRow(
                label: l10n.scheduledDate,
                value: '${date.day.toString().padLeft(2, '0')}/'
                    '${date.month.toString().padLeft(2, '0')}/${date.year}',
                onTap: () async {
                  final picked = await pickDay(ctx, date);
                  if (picked != null) setState(() => date = picked);
                },
              ),
              PickerRow(
                label: l10n.scheduledTime,
                value: time,
                onTap: () async {
                  final picked = await pickTime(ctx, time);
                  if (picked != null) setState(() => time = picked);
                },
              ),
              SizedBox(width: double.infinity, child: OrvikButton(
                label: l10n.save, icon: Icons.event_outlined,
                onPressed: () async {
                  final online = await widget.state.updateOrder(_order, {
                    'scheduledDate': date.toIso8601String().substring(0, 10),
                    'scheduledTime': time,
                  });
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  if (!mounted) return;
                  setState(() => _order = widget.state.route
                      .firstWhere((o) => o.id == _order.id, orElse: () => _order));
                  showToast(context,
                      online ? l10n.orderRescheduled : l10n.savedOffline);
                },
              )),
            ]),
          ),
        );
      }),
    );
  }

  Future<void> _resolveConflict({required bool keepMine}) async {
    final l10n = AppLocalizations.of(context);
    final ok = await widget.state.resolveConflict(_order, keepMine: keepMine);
    if (!mounted) return;
    setState(() => _order = widget.state.route
        .firstWhere((o) => o.id == _order.id, orElse: () => _order));
    showToast(context, ok ? l10n.conflictResolvedToast : l10n.savedOffline);
  }

  Future<void> _cancelOrder() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirm(
      context,
      title: l10n.cancelOrder,
      body: l10n.cancelOrderBody,
      confirmLabel: l10n.cancelOrder,
    );
    if (!confirmed) return;
    final online = await widget.state.updateOrder(_order, {'status': 'cancelada'});
    if (!mounted) return;
    setState(() => _order = widget.state.route
        .firstWhere((o) => o.id == _order.id, orElse: () => _order));
    showToast(context, online ? l10n.orderCancelled : l10n.savedOffline);
  }

  Future<void> _addPart() async {
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    final part = await showSelector<Part>(context, title: l10n.parts,
        options: state.parts.map((p) => (
              p, '${p.name} · ${l10n.stockQty}: ${p.stock}',
              Icons.inventory_2_outlined)).toList());
    if (part == null || !mounted) return;
    try {
      final res = await state.api.post(
          '/api/work-orders/${_order.id}/parts',
          {'partId': part.id, 'quantity': 1});
      await state.refreshAll();
      if (mounted) {
        setState(() => _order = WorkOrder.fromJson(res['order'] as Json));
      }
    } on Exception {
      if (mounted) showToast(context, l10n.errorGeneric, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    final before = _order.photos.where((p) => p.kind == 'antes').toList();
    final after = _order.photos.where((p) => p.kind == 'depois').toList();
    final active = _order.status != 'concluida' && _order.status != 'cancelada';
    return ListView(
      padding: const EdgeInsets.only(bottom: 36),
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(18, 18, 18, 0),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: OrvikColors.surface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: OrvikColors.line),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              PhotoThumb(url: state.api.mediaUrl(_order.clientPhoto), size: 58,
                  label: _order.clientName),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(_order.title, style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w600, height: 1.15)),
                const SizedBox(height: 4),
                Text(_order.clientName, style: const TextStyle(
                    fontSize: 13, color: OrvikColors.inkSoft)),
                if (_order.equipmentName != null)
                  Text(_order.equipmentName!, style: const TextStyle(
                      fontSize: 13, color: OrvikColors.inkSoft)),
                if (_order.technicianName != null)
                  Text('${l10n.assignedTo}: ${_order.technicianName}',
                      style: const TextStyle(fontSize: 13, color: OrvikColors.inkSoft)),
              ])),
              StatusChip(status: _order.status),
            ]),
            if (_order.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(_order.description, style: const TextStyle(fontSize: 13)),
            ],
            if (_order.effectiveAddress.isNotEmpty) ...[
              const SizedBox(height: 14),
              Row(children: [
                const Icon(Icons.place_outlined, color: OrvikColors.action, size: 19),
                const SizedBox(width: 7),
                Expanded(child: Text(_order.effectiveAddress,
                    style: const TextStyle(fontSize: 13))),
                if (_order.mapUrl != null)
                  OrvikButton(label: l10n.openMap, filled: false,
                      icon: Icons.navigation_outlined,
                      onPressed: () => launchUrl(Uri.parse(_order.mapUrl!),
                          mode: LaunchMode.externalApplication)),
              ]),
            ],
            if (_order.conflictNote != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: OrvikColors.warn.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: OrvikColors.warn),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.warning_amber_outlined, color: OrvikColors.warn),
                  const SizedBox(width: 10),
                  Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l10n.conflictTitle, style: const TextStyle(
                        fontWeight: FontWeight.w600, color: OrvikColors.warn)),
                    Text(l10n.conflictBody, style: const TextStyle(fontSize: 13)),
                    Text(_order.conflictNote!, style: const TextStyle(
                        fontSize: 13, color: OrvikColors.inkSoft)),
                    const SizedBox(height: 10),
                    Wrap(spacing: 10, runSpacing: 8, children: [
                      OrvikButton(label: l10n.conflictKeepMine, icon: Icons.sync_outlined,
                          onPressed: () => _resolveConflict(keepMine: true)),
                      OrvikButton(label: l10n.conflictKeepServer, filled: false,
                          onPressed: () => _resolveConflict(keepMine: false)),
                    ]),
                  ])),
                ]),
              ),
            ],
            if (widget.inspector) ...[
              const SizedBox(height: 14),
              Wrap(spacing: 10, runSpacing: 10, children: [
                OrvikButton(label: l10n.openSheet, filled: false,
                    icon: Icons.open_in_new_outlined,
                    onPressed: () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) =>
                            OrderDetailScreen(state: state, order: _order)))),
                if (active) ...[
                  OrvikButton(label: l10n.reschedule, filled: false,
                      icon: Icons.event_outlined, onPressed: _reschedule),
                  OrvikButton(label: l10n.cancelOrder, filled: false,
                      icon: Icons.block_outlined, danger: false, onPressed: _cancelOrder),
                ],
              ]),
            ],
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
          child: Wrap(spacing: 10, runSpacing: 10, children: [
            if (_order.status == 'agendada')
              OrvikButton(label: l10n.iAmOnTheWay, icon: Icons.directions_car_outlined,
                  onPressed: () => _setStatus('a_caminho')),
            if (_order.status == 'a_caminho')
              OrvikButton(label: l10n.iStarted, icon: Icons.handyman_outlined,
                  onPressed: () => _setStatus('em_execucao')),
            if (_order.status == 'em_execucao') ...[
              OrvikButton(label: l10n.iFinish, icon: Icons.check_circle_outline,
                  onPressed: () => _setStatus('concluida')),
              OrvikButton(label: l10n.iPause, filled: false,
                  icon: Icons.pause_circle_outline,
                  onPressed: () => _setStatus('pausada')),
            ],
            if (_order.status == 'pausada')
              OrvikButton(label: l10n.resume, icon: Icons.play_arrow_outlined,
                  onPressed: () => _setStatus('em_execucao')),
            if (!widget.inspector && active) ...[
              OrvikButton(label: l10n.reschedule, filled: false,
                  icon: Icons.event_outlined, onPressed: _reschedule),
              OrvikButton(label: l10n.cancelOrder, filled: false,
                  icon: Icons.block_outlined, onPressed: _cancelOrder),
            ],
          ]),
        ),
        SectionTitle(l10n.checklist),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: OrvikColors.surface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: OrvikColors.line),
          ),
          child: Column(children: [
            ..._order.checklist.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(children: [
                    OrvikCheckbox(
                      value: item.done,
                      onChanged: (value) async {
                        await state.toggleChecklist(_order, item, value);
                        if (mounted) setState(() {});
                      },
                    ),
                    Expanded(
                      child: Text(item.label,
                          style: TextStyle(fontSize: 13,
                              decoration: item.done ? TextDecoration.lineThrough : null)),
                    ),
                  ]),
                )),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 12),
              child: Row(children: [
                Expanded(child: TextField(
                  controller: _newItem,
                  cursorColor: OrvikColors.action,
                  style: const TextStyle(fontSize: 13.5),
                  decoration: InputDecoration(hintText: l10n.addChecklistItem,
                      border: InputBorder.none,
                      hintStyle: const TextStyle(color: OrvikColors.inkSoft)),
                )),
                OrvikButton(label: l10n.addChecklistItem, filled: false,
                    icon: Icons.add,
                    onPressed: () async {
                      if (_newItem.text.trim().isEmpty) return;
                      final res = await state.api.post(
                          '/api/work-orders/${_order.id}/checklist',
                          {'label': _newItem.text.trim()});
                      _newItem.clear();
                      if (mounted) {
                        setState(() => _order = WorkOrder.fromJson(res['order'] as Json));
                      }
                    }),
              ]),
            ),
          ]),
        ),
        _PhotoRow(title: l10n.photosBefore, photos: before, state: state,
            onAdd: () => _addPhoto('antes')),
        _PhotoRow(title: l10n.photosAfter, photos: after, state: state,
            onAdd: () => _addPhoto('depois')),
        SectionTitle(l10n.partsUsed,
            trailing: Text(money(_order.partsTotalCents, state.localeCode),
                style: tabular.copyWith(fontWeight: FontWeight.w600))),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 18),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: OrvikColors.surface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: OrvikColors.line),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ..._order.parts.map((part) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    Expanded(child: Text('${part.quantity} × ${part.partName}',
                        style: const TextStyle(fontSize: 13))),
                    Text(money(part.quantity * part.unitPriceCents, state.localeCode),
                        style: tabular),
                  ]),
                )),
            OrvikButton(label: l10n.addPart, filled: false, icon: Icons.add,
                onPressed: _addPart),
          ]),
        ),
        SectionTitle('${l10n.travelTime} · ${l10n.executionTime}'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(children: [
            Expanded(child: OrvikField(label: l10n.travelTime, controller: _travel,
                keyboardType: TextInputType.number)),
            const SizedBox(width: 14),
            Expanded(child: OrvikField(label: l10n.executionTime, controller: _execution,
                keyboardType: TextInputType.number)),
          ]),
        ),
        SectionTitle(l10n.signature),
        SignatureBlock(state: state, order: _order,
            onSigned: (order) => setState(() => _order = order)),
      ],
    );
  }
}

class _PhotoRow extends StatelessWidget {
  const _PhotoRow({required this.title, required this.photos,
    required this.state, required this.onAdd});
  final String title;
  final List<OrderPhoto> photos;
  final AppState state;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionTitle(title),
      SizedBox(
        height: 96,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          children: [
            ...photos.map((photo) => Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: PhotoThumb(url: state.api.mediaUrl(photo.path), size: 96),
                )),
            InkWell(
              onTap: onAdd,
              borderRadius: BorderRadius.circular(6),
              child: Container(
                width: 96, height: 96,
                decoration: BoxDecoration(
                  color: OrvikColors.surface,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: OrvikColors.line),
                ),
                child: const Column(mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo_outlined, color: OrvikColors.action),
                      SizedBox(height: 6),
                      Icon(Icons.photo_camera_outlined,
                          color: OrvikColors.inkSoft, size: 16),
                    ]),
              ),
            ),
          ],
        ),
      ),
    ]);
  }
}
