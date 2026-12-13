import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

/// Company profile with logo, team, language, offline queue and conflicts.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final company = state.company;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings,
          style: const TextStyle(fontWeight: FontWeight.w700))),
      body: ListView(padding: const EdgeInsets.only(bottom: 36), children: [
        SectionTitle(l10n.company),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 18),
          padding: const EdgeInsets.all(16),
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
                await state.api.uploadPhoto(
                    '/api/company/logo', await file.readAsBytes(), file.name);
                await state.refreshAll();
              },
              child: Stack(children: [
                PhotoThumb(url: state.api.mediaUrl(company?.logoPath), size: 72,
                    label: l10n.logo),
                Positioned(
                  right: 4, bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                        color: OrvikColors.action,
                        borderRadius: BorderRadius.circular(5)),
                    child: const Icon(Icons.photo_camera_outlined,
                        color: Colors.white, size: 14),
                  ),
                ),
              ]),
            ),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(company?.name ?? 'Orvik', style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w700)),
              Text('${state.user?.name ?? ''} · '
                  '${state.user?.isManager == true ? l10n.roleManager : l10n.roleTechnician}',
                  style: const TextStyle(color: OrvikColors.inkSoft)),
              Text(l10n.logo, style: const TextStyle(
                  fontSize: 13, color: OrvikColors.inkSoft)),
            ])),
          ]),
        ),
        SectionTitle(l10n.sync),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 18),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: OrvikColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: OrvikColors.line),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(state.online ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
                  color: state.online ? OrvikColors.ok : OrvikColors.warn),
              const SizedBox(width: 10),
              Expanded(child: Text(state.pendingCount == 0
                  ? l10n.syncedOk
                  : l10n.pendingSync(state.pendingCount))),
            ]),
            if (state.conflicts.isNotEmpty) ...[
              const SizedBox(height: 12),
              ...state.conflicts.map((conflict) => Row(children: [
                    const Icon(Icons.warning_amber_outlined,
                        color: OrvikColors.danger, size: 19),
                    const SizedBox(width: 8),
                    Expanded(child: Text(
                        '${l10n.conflictTitle}: ${conflict.reason}',
                        style: const TextStyle(color: OrvikColors.danger,
                            fontWeight: FontWeight.w600))),
                  ])),
              const SizedBox(height: 6),
              Text(l10n.conflictBody,
                  style: const TextStyle(color: OrvikColors.inkSoft, fontSize: 14)),
            ],
            const SizedBox(height: 14),
            OrvikButton(label: l10n.syncNow, icon: Icons.sync_outlined,
                onPressed: () async {
                  await state.syncNow();
                  if (context.mounted) showToast(context, l10n.syncedOk);
                }),
          ]),
        ),
        SectionTitle(l10n.team, trailing: state.user?.isManager == true
            ? OrvikButton(label: l10n.newUser, filled: false, icon: Icons.add,
                onPressed: () => _newUser(context))
            : null),
        ...state.team.map((member) => Container(
              margin: const EdgeInsets.fromLTRB(18, 0, 18, 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: OrvikColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: OrvikColors.line),
              ),
              child: Row(children: [
                CircleAvatar(
                  backgroundColor: OrvikColors.surfaceAlt,
                  child: Text(member.name.isEmpty ? '?' : member.name[0],
                      style: const TextStyle(color: OrvikColors.field,
                          fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 13),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(member.name, style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
                  Text(member.email, style: const TextStyle(
                      color: OrvikColors.inkSoft, fontSize: 14)),
                ])),
                Text(member.isManager ? l10n.roleManager : l10n.roleTechnician,
                    style: const TextStyle(fontWeight: FontWeight.w600,
                        color: OrvikColors.action)),
              ]),
            )),
        SectionTitle(l10n.language),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Wrap(spacing: 10, children: [
            for (final (code, label) in [
              ('pt', 'Português'), ('en', 'English'), ('es', 'Español'),
            ])
              ChoiceChip(
                label: Text(label),
                selected: state.localeCode == code,
                selectedColor: OrvikColors.surfaceAlt,
                side: const BorderSide(color: OrvikColors.line),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7)),
                onSelected: (_) => state.setLocale(code),
              ),
          ]),
        ),
        const SizedBox(height: 30),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: OrvikButton(
            label: l10n.logout, filled: false, icon: Icons.logout_outlined,
            onPressed: () async {
              final confirmed = await showConfirm(context,
                  title: l10n.logout, body: l10n.savedOffline,
                  confirmLabel: l10n.logout);
              if (confirmed) await state.logout();
            },
          ),
        ),
      ]),
    );
  }

  Future<void> _newUser(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController();
    final email = TextEditingController();
    final password = TextEditingController();
    var role = 'tecnico';
    await showModalBottomSheet<void>(
      context: context, isScrollControlled: true,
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
                Text(l10n.newUser,
                    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
                const SizedBox(height: 18),
                OrvikField(label: l10n.yourName, controller: name),
                OrvikField(label: l10n.email, controller: email,
                    keyboardType: TextInputType.emailAddress),
                OrvikField(label: l10n.password, controller: password, obscure: true),
                Wrap(spacing: 10, children: [
                  ChoiceChip(
                    label: Text(l10n.roleTechnician),
                    selected: role == 'tecnico',
                    selectedColor: OrvikColors.surfaceAlt,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7)),
                    onSelected: (_) => setState(() => role = 'tecnico'),
                  ),
                  ChoiceChip(
                    label: Text(l10n.roleManager),
                    selected: role == 'gestor',
                    selectedColor: OrvikColors.surfaceAlt,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7)),
                    onSelected: (_) => setState(() => role = 'gestor'),
                  ),
                ]),
                const SizedBox(height: 18),
                SizedBox(width: double.infinity, child: OrvikButton(
                  label: l10n.save, icon: Icons.person_add_outlined,
                  onPressed: () async {
                    await state.api.post('/api/users', {
                      'name': name.text, 'email': email.text,
                      'password': password.text, 'role': role,
                    });
                    await state.refreshAll();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                )),
              ]),
            ),
          ),
        );
      }),
    );
  }
}
