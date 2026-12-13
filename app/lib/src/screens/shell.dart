import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'agenda.dart';
import 'billing.dart';
import 'clients.dart';
import 'order_detail.dart';
import 'order_form.dart';
import 'settings.dart';
import 'stock.dart';

/// App shell: white bottom bar on the phone, white rail on wide screens.
/// The day route is list + detail on wide screens.
class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key, required this.state});
  final AppState state;
  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final destinations = [
      (Icons.route_outlined, l10n.routeToday),
      (Icons.calendar_month_outlined, l10n.agenda),
      (Icons.storefront_outlined, l10n.clients),
      (Icons.inventory_2_outlined, l10n.stock),
      (Icons.payments_outlined, l10n.billing),
      (Icons.settings_outlined, l10n.settings),
    ];
    final pages = [
      RouteScreen(state: widget.state),
      AgendaScreen(state: widget.state),
      ClientsScreen(state: widget.state),
      StockScreen(state: widget.state),
      BillingScreen(state: widget.state),
      SettingsScreen(state: widget.state),
    ];
    final body = AnimatedSwitcher(
      duration: reducedMotion(context) ? Duration.zero : const Duration(milliseconds: 180),
      child: KeyedSubtree(key: ValueKey(_tab), child: pages[_tab]),
    );
    if (wide) {
      return Scaffold(
        body: Row(children: [
          _Rail(
            destinations: destinations, selected: _tab,
            company: widget.state.company?.name ?? 'Orvik',
            pending: widget.state.pendingCount,
            onSelect: (i) => setState(() => _tab = i),
          ),
          Expanded(child: body),
        ]),
      );
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        backgroundColor: OrvikColors.surface,
        indicatorColor: OrvikColors.fieldSoft,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: destinations
            .map((d) => NavigationDestination(icon: Icon(d.$1), label: d.$2))
            .toList(),
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({required this.destinations, required this.selected,
    required this.company, required this.pending, required this.onSelect});
  final List<(IconData, String)> destinations;
  final int selected, pending;
  final String company;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      decoration: const BoxDecoration(
        color: OrvikColors.surface,
        border: Border(right: BorderSide(color: OrvikColors.line)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 28, height: 28,
            decoration: BoxDecoration(
                color: OrvikColors.fieldDeep, borderRadius: BorderRadius.circular(6)),
            child: const Icon(Icons.route_outlined, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 10),
          const Text('Orvik', style: TextStyle(
              color: OrvikColors.cream, fontSize: 15, fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 8),
        Text(company, style: const TextStyle(color: OrvikColors.inkSoft, fontSize: 13),
            overflow: TextOverflow.ellipsis),
        const SizedBox(height: 20),
        ...destinations.indexed.map((entry) {
          final (i, d) = entry;
          final active = i == selected;
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Material(
              color: active ? OrvikColors.fieldSoft : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              child: InkWell(
                onTap: () => onSelect(i),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Row(children: [
                    Icon(d.$1, size: 16,
                        color: active ? OrvikColors.action : OrvikColors.inkSoft),
                    const SizedBox(width: 12),
                    Text(d.$2, style: TextStyle(
                        color: active ? OrvikColors.ink : OrvikColors.inkSoft,
                        fontSize: 13,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w400)),
                  ]),
                ),
              ),
            ),
          );
        }),
        const Spacer(),
        if (pending > 0)
          Row(children: [
            const Icon(Icons.cloud_off_outlined, color: OrvikColors.action, size: 16),
            const SizedBox(width: 8),
            Expanded(child: Text(
                AppLocalizations.of(context).pendingSync(pending),
                style: const TextStyle(color: OrvikColors.inkSoft, fontSize: 13))),
          ]),
      ]),
    );
  }
}

class RouteScreen extends StatelessWidget {
  const RouteScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l10n.routeToday, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(state.today, style: tabular.copyWith(
              fontSize: 13, color: OrvikColors.inkSoft)),
        ]),
        actions: [
          if (state.pendingCount > 0)
            IconButton(
              tooltip: l10n.syncNow,
              icon: Badge(
                label: Text('${state.pendingCount}'),
                child: const Icon(Icons.sync_outlined),
              ),
              onPressed: () async {
                await state.syncNow();
                if (context.mounted) showToast(context, l10n.syncedOk);
              },
            ),
          IconButton(
            tooltip: l10n.newOrder,
            icon: const Icon(Icons.add),
            onPressed: () => showNewOrder(context, state),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: state.refreshAll,
        color: OrvikColors.action,
        child: state.route.isEmpty
            ? ListView(children: [
                EmptyState(
                  icon: Icons.route_outlined,
                  message: l10n.emptyRoute,
                  action: OrvikButton(
                    label: l10n.newOrder, icon: Icons.add,
                    onPressed: () => showNewOrder(context, state)),
                ),
              ])
            : _RouteBody(state: state),
      ),
    );
  }
}

/// List + detail: on wide screens the next stop stays open beside the list.
class _RouteBody extends StatelessWidget {
  const _RouteBody({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final list = ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      itemCount: state.route.length,
      itemBuilder: (context, i) => _StopCard(
          state: state, order: state.route[i], index: i,
          last: i == state.route.length - 1),
    );
    if (MediaQuery.sizeOf(context).width < 1100) return list;
    final next = state.route.firstWhere(
      (o) => o.status != 'concluida' && o.status != 'cancelada',
      orElse: () => state.route.first,
    );
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(flex: 5, child: list),
      Expanded(
        flex: 4,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(0, 16, 16, 28),
          child: _RouteDetail(state: state, order: next),
        ),
      ),
    ]);
  }
}

class _RouteDetail extends StatelessWidget {
  const _RouteDetail({required this.state, required this.order});
  final AppState state;
  final WorkOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              width: 120,
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 12, color: OrvikColors.inkSoft)),
            ),
            Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
          ]),
        );
    return Material(
      color: OrvikColors.surface,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => OrderDetailScreen(state: state, order: order))),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: OrvikColors.line),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              PhotoThumb(
                  url: state.api.mediaUrl(order.clientPhoto), size: 40,
                  label: order.clientName),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${order.scheduledTime} · ${order.code}',
                      style: tabular.copyWith(
                          fontSize: 12, color: OrvikColors.inkSoft)),
                  Text(order.title,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                ]),
              ),
              StatusStamp(status: order.status, small: true),
            ]),
            const SizedBox(height: 8),
            const Divider(height: 1),
            row(l10n.client, order.clientName),
            if (order.effectiveAddress.isNotEmpty)
              row(l10n.address, order.effectiveAddress),
            if ((order.equipmentName ?? '').isNotEmpty)
              row(l10n.equipment, order.equipmentName!),
            if (order.description.isNotEmpty)
              row(l10n.description, order.description),
            row(l10n.checklist,
                '${order.checklist.where((c) => c.done).length}/${order.checklist.length}'),
          ]),
        ),
      ),
    );
  }
}

class _StopCard extends StatelessWidget {
  const _StopCard({required this.state, required this.order,
    required this.index, required this.last});
  final AppState state;
  final WorkOrder order;
  final int index;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final active = order.status == 'a_caminho' || order.status == 'em_execucao';
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 32,
          child: Column(children: [
            Container(
              width: 24, height: 24, alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? OrvikColors.action : OrvikColors.surface,
                shape: BoxShape.circle,
                border: Border.all(
                    color: active ? OrvikColors.action : OrvikColors.line, width: 1),
              ),
              child: Text('${index + 1}',
                  style: tabular.copyWith(fontWeight: FontWeight.w600,
                      color: active ? Colors.white : OrvikColors.ink)),
            ),
            if (!last)
              Expanded(child: Container(width: 1, color: OrvikColors.line)),
          ]),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: OrvikColors.surface,
              borderRadius: BorderRadius.circular(6),
              child: InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => OrderDetailScreen(state: state, order: order))),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: OrvikColors.line),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      PhotoThumb(
                          url: state.api.mediaUrl(order.clientPhoto), size: 40,
                          label: order.clientName),
                      const SizedBox(width: 12),
                      Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${order.scheduledTime} · ${order.code}',
                            style: tabular.copyWith(fontSize: 13,
                                color: OrvikColors.inkSoft, fontWeight: FontWeight.w600)),
                        Text(order.title, style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                        Text(order.clientName, style: const TextStyle(
                            fontSize: 13, color: OrvikColors.inkSoft)),
                      ])),
                      if (MediaQuery.sizeOf(context).width >= 600)
                        StatusStamp(status: order.status, small: true),
                    ]),
                    if (MediaQuery.sizeOf(context).width < 600) ...[
                      const SizedBox(height: 10),
                      Align(alignment: Alignment.centerLeft,
                          child: StatusStamp(status: order.status, small: true)),
                    ],
                    if (order.effectiveAddress.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Row(children: [
                        const Icon(Icons.place_outlined, size: 16,
                            color: OrvikColors.inkSoft),
                        const SizedBox(width: 6),
                        Expanded(child: Text(order.effectiveAddress,
                            style: const TextStyle(fontSize: 13),
                            overflow: TextOverflow.ellipsis)),
                      ]),
                    ],
                    if (order.conflictNote != null) ...[
                      const SizedBox(height: 10),
                      Row(children: [
                        const Icon(Icons.warning_amber_outlined, size: 16,
                            color: OrvikColors.danger),
                        const SizedBox(width: 6),
                        Expanded(child: Text(
                            AppLocalizations.of(context).conflictTitle,
                            style: const TextStyle(color: OrvikColors.danger,
                                fontWeight: FontWeight.w600))),
                      ]),
                    ],
                  ]),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
