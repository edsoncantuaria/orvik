import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class ClientsScreen extends StatelessWidget {
  const ClientsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.clients,
          style: const TextStyle(fontWeight: FontWeight.w700))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _newClient(context),
        backgroundColor: OrvikColors.action,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
        icon: const Icon(Icons.add),
        label: Text(l10n.newClient),
      ),
      body: state.clients.isEmpty
          ? EmptyState(icon: Icons.storefront_outlined, message: l10n.emptyClients)
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 90),
              itemCount: state.clients.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final client = state.clients[i];
                return Material(
                  color: OrvikColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => ClientDetailScreen(state: state, client: client))),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: OrvikColors.line),
                      ),
                      child: Row(children: [
                        PhotoThumb(url: state.api.mediaUrl(client.photoPath),
                            size: 56, label: client.name),
                        const SizedBox(width: 14),
                        Expanded(child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(client.name, style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w700)),
                          if (client.address.isNotEmpty)
                            Text(client.address, style: const TextStyle(
                                color: OrvikColors.inkSoft, fontSize: 14.5)),
                          if (client.phone.isNotEmpty)
                            Text(client.phone, style: tabular.copyWith(
                                color: OrvikColors.inkSoft, fontSize: 14)),
                        ])),
                        const Icon(Icons.chevron_right_outlined,
                            color: OrvikColors.inkSoft),
                      ]),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _newClient(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController();
    final address = TextEditingController();
    final phone = TextEditingController();
    final email = TextEditingController();
    await showModalBottomSheet<void>(
      context: context, isScrollControlled: true,
      backgroundColor: OrvikColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(8))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20,
              20 + MediaQuery.viewInsetsOf(ctx).bottom),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n.newClient,
                  style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
              const SizedBox(height: 18),
              OrvikField(label: l10n.clientName, controller: name),
              OrvikField(label: l10n.address, controller: address),
              OrvikField(label: l10n.phone, controller: phone,
                  keyboardType: TextInputType.phone),
              OrvikField(label: l10n.email, controller: email,
                  keyboardType: TextInputType.emailAddress),
              SizedBox(width: double.infinity, child: OrvikButton(
                label: l10n.save, icon: Icons.storefront_outlined,
                onPressed: () async {
                  await state.api.post('/api/clients', {
                    'name': name.text, 'address': address.text,
                    'phone': phone.text, 'email': email.text,
                  });
                  await state.refreshAll();
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              )),
            ]),
          ),
        ),
      ),
    );
  }
}

class ClientDetailScreen extends StatefulWidget {
  const ClientDetailScreen({super.key, required this.state, required this.client});
  final AppState state;
  final Client client;
  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> {
  List<Equipment> _equipments = [];
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    _photoPath = widget.client.photoPath;
    _load();
  }

  Future<void> _load() async {
    final res = await widget.state.api
        .get('/api/equipments?clientId=${widget.client.id}');
    if (!mounted) return;
    setState(() => _equipments = ((res['equipments'] as List?) ?? [])
        .map((e) => Equipment.fromJson(e as Json)).toList());
  }

  Future<void> _uploadFacade() async {
    final file = await pickPhoto(context);
    if (file == null) return;
    final res = await widget.state.api.uploadPhoto(
        '/api/clients/${widget.client.id}/photo', await file.readAsBytes(), file.name);
    await widget.state.refreshAll();
    if (mounted) setState(() => _photoPath = res['photoPath'] as String?);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final client = widget.client;
    return Scaffold(
      appBar: AppBar(title: Text(client.name,
          style: const TextStyle(fontWeight: FontWeight.w700))),
      body: ListView(padding: const EdgeInsets.only(bottom: 36), children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            InkWell(
              onTap: _uploadFacade,
              borderRadius: BorderRadius.circular(7),
              child: Stack(children: [
                PhotoThumb(url: widget.state.api.mediaUrl(_photoPath), size: 104,
                    label: client.name),
                Positioned(
                  right: 6, bottom: 6,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                        color: OrvikColors.action,
                        borderRadius: BorderRadius.circular(6)),
                    child: const Icon(Icons.photo_camera_outlined,
                        color: Colors.white, size: 16),
                  ),
                ),
              ]),
            ),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(l10n.facadePhoto, style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600,
                  color: OrvikColors.inkSoft)),
              const SizedBox(height: 8),
              if (client.address.isNotEmpty) Text(client.address,
                  style: const TextStyle(fontSize: 15.5)),
              if (client.phone.isNotEmpty) Text(client.phone, style: tabular),
              if (client.email.isNotEmpty) Text(client.email),
            ])),
          ]),
        ),
        SectionTitle(l10n.equipments, trailing: OrvikButton(
          label: l10n.newEquipment, filled: false, icon: Icons.add,
          onPressed: () => _newEquipment(context),
        )),
        if (_equipments.isEmpty)
          EmptyState(icon: Icons.precision_manufacturing_outlined,
              message: l10n.emptyStock),
        ..._equipments.map((equipment) => Container(
              margin: const EdgeInsets.fromLTRB(18, 0, 18, 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: OrvikColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: OrvikColors.line),
              ),
              child: Row(children: [
                InkWell(
                  onTap: () async {
                    final file = await pickPhoto(context);
                    if (file == null) return;
                    await widget.state.api.uploadPhoto(
                        '/api/equipments/${equipment.id}/photo',
                        await file.readAsBytes(), file.name);
                    await _load();
                  },
                  child: PhotoThumb(
                      url: widget.state.api.mediaUrl(equipment.photoPath), size: 56,
                      label: equipment.name),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(equipment.name, style: const TextStyle(
                      fontSize: 16.5, fontWeight: FontWeight.w700)),
                  Text([equipment.brand, equipment.model, equipment.serial]
                      .where((v) => v.isNotEmpty).join(' · '),
                      style: const TextStyle(color: OrvikColors.inkSoft)),
                ])),
              ]),
            )),
      ]),
    );
  }

  Future<void> _newEquipment(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController();
    final brand = TextEditingController();
    final model = TextEditingController();
    final serial = TextEditingController();
    await showModalBottomSheet<void>(
      context: context, isScrollControlled: true,
      backgroundColor: OrvikColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(8))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20,
              20 + MediaQuery.viewInsetsOf(ctx).bottom),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n.newEquipment,
                  style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
              const SizedBox(height: 18),
              OrvikField(label: l10n.equipment, controller: name),
              OrvikField(label: l10n.brand, controller: brand),
              OrvikField(label: l10n.model, controller: model),
              OrvikField(label: l10n.serial, controller: serial),
              SizedBox(width: double.infinity, child: OrvikButton(
                label: l10n.save, icon: Icons.precision_manufacturing_outlined,
                onPressed: () async {
                  await widget.state.api.post('/api/equipments', {
                    'clientId': widget.client.id, 'name': name.text,
                    'brand': brand.text, 'model': model.text, 'serial': serial.text,
                  });
                  await _load();
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              )),
            ]),
          ),
        ),
      ),
    );
  }
}
