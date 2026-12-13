import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'signature.dart';

/// The job sheet: status stamp, checklist, before/after photos, parts,
/// travel/work time and the client signature, all on one sheet.
class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.state, required this.order});
  final AppState state;
  final WorkOrder order;
  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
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
    showToast(context, online ? l10n.syncedOk : l10n.savedOffline);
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    final before = _order.photos.where((p) => p.kind == 'antes').toList();
    final after = _order.photos.where((p) => p.kind == 'depois').toList();
    return Scaffold(
      appBar: AppBar(title: Text('${_order.code} · ${_order.scheduledTime}',
          style: tabular.copyWith(fontWeight: FontWeight.w700))),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 36),
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(18, 18, 18, 0),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: OrvikColors.surface,
              borderRadius: BorderRadius.circular(8),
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
                      fontSize: 21, fontWeight: FontWeight.w700, height: 1.15)),
                  const SizedBox(height: 4),
                  Text(_order.clientName, style: const TextStyle(
                      fontSize: 15.5, color: OrvikColors.inkSoft)),
                  if (_order.equipmentName != null)
                    Text(_order.equipmentName!, style: const TextStyle(
                        fontSize: 14.5, color: OrvikColors.inkSoft)),
                ])),
                StatusStamp(status: _order.status),
              ]),
              if (_order.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(_order.description, style: const TextStyle(fontSize: 15.5)),
              ],
              if (_order.effectiveAddress.isNotEmpty) ...[
                const SizedBox(height: 14),
                Row(children: [
                  const Icon(Icons.place_outlined, color: OrvikColors.action, size: 19),
                  const SizedBox(width: 7),
                  Expanded(child: Text(_order.effectiveAddress,
                      style: const TextStyle(fontSize: 15))),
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
                    color: const Color(0xFFF7E8DF),
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: OrvikColors.danger),
                  ),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Icon(Icons.warning_amber_outlined, color: OrvikColors.danger),
                    const SizedBox(width: 10),
                    Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(l10n.conflictTitle, style: const TextStyle(
                          fontWeight: FontWeight.w700, color: OrvikColors.danger)),
                      Text(l10n.conflictBody, style: const TextStyle(fontSize: 14)),
                      Text(_order.conflictNote!, style: const TextStyle(
                          fontSize: 13, color: OrvikColors.inkSoft)),
                    ])),
                  ]),
                ),
              ],
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
            child: Wrap(spacing: 10, runSpacing: 10, children: [
              if (_order.status == 'agendada')
                OrvikButton(label: l10n.iAmOnTheWay, icon: Icons.directions_car_outlined,
                    onPressed: () => _setStatus('a_caminho')),
              if (_order.status == 'a_caminho' || _order.status == 'pausada')
                OrvikButton(label: l10n.iStarted, icon: Icons.handyman_outlined,
                    onPressed: () => _setStatus('em_execucao')),
              if (_order.status == 'em_execucao')
                OrvikButton(label: l10n.iPause, filled: false,
                    icon: Icons.pause_circle_outline,
                    onPressed: () => _setStatus('pausada')),
              if (_order.status != 'concluida' && _order.status != 'cancelada')
                OrvikButton(label: l10n.iFinish, icon: Icons.verified_outlined,
                    onPressed: () => _setStatus('concluida')),
            ]),
          ),
          SectionTitle(l10n.checklist),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: OrvikColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: OrvikColors.line),
            ),
            child: Column(children: [
              ..._order.checklist.map((item) => CheckboxListTile(
                    value: item.done,
                    activeColor: OrvikColors.action,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(item.label,
                        style: TextStyle(fontSize: 15.5,
                            decoration: item.done ? TextDecoration.lineThrough : null)),
                    onChanged: (value) async {
                      await state.toggleChecklist(_order, item, value ?? false);
                      if (mounted) setState(() {});
                    },
                  )),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
                child: Row(children: [
                  Expanded(child: TextField(
                    controller: _newItem,
                    decoration: InputDecoration(hintText: l10n.addChecklistItem,
                        border: InputBorder.none),
                  )),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline, color: OrvikColors.action),
                    onPressed: () async {
                      if (_newItem.text.trim().isEmpty) return;
                      final res = await state.api.post(
                          '/api/work-orders/${_order.id}/checklist',
                          {'label': _newItem.text.trim()});
                      _newItem.clear();
                      if (mounted) {
                        setState(() => _order = WorkOrder.fromJson(res['order'] as Json));
                      }
                    },
                  ),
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
                  style: tabular.copyWith(fontWeight: FontWeight.w700))),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 18),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: OrvikColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: OrvikColors.line),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ..._order.parts.map((part) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(children: [
                      Expanded(child: Text('${part.quantity} × ${part.partName}',
                          style: const TextStyle(fontSize: 15.5))),
                      Text(money(part.quantity * part.unitPriceCents, state.localeCode),
                          style: tabular),
                    ]),
                  )),
              OrvikButton(label: l10n.addPart, filled: false, icon: Icons.add,
                  onPressed: () async {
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
                      if (context.mounted) showToast(context, l10n.errorGeneric, error: true);
                    }
                  }),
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
      ),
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
              borderRadius: BorderRadius.circular(7),
              child: Container(
                width: 96, height: 96,
                decoration: BoxDecoration(
                  color: OrvikColors.surface,
                  borderRadius: BorderRadius.circular(7),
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

