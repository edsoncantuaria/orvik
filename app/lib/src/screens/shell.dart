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

/// App shell: standard bottom bar on the phone, rail on wide screens.
/// The main screen is the day route: a vertical line of stops, each stop
/// a job sheet with its status stamp.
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
        indicatorColor: OrvikColors.surfaceAlt,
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
      width: 228,
      color: OrvikColors.field,
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
                color: OrvikColors.lime, borderRadius: BorderRadius.circular(7)),
            child: const Icon(Icons.route_outlined, color: OrvikColors.fieldDeep, size: 21),
          ),
          const SizedBox(width: 10),
          const Text('Orvik', style: TextStyle(
              color: OrvikColors.cream, fontSize: 22, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 8),
        Text(company, style: const TextStyle(color: Color(0xFFC9D8B2), fontSize: 14),
            overflow: TextOverflow.ellipsis),
        const SizedBox(height: 26),
        ...destinations.indexed.map((entry) {
          final (i, d) = entry;
          final active = i == selected;
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Material(
              color: active ? OrvikColors.fieldSoft : Colors.transparent,
              borderRadius: BorderRadius.circular(7),
              child: InkWell(
                onTap: () => onSelect(i),
                borderRadius: BorderRadius.circular(7),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  child: Row(children: [
                    Icon(d.$1, size: 21,
                        color: active ? OrvikColors.lime : OrvikColors.cream),
                    const SizedBox(width: 12),
                    Text(d.$2, style: TextStyle(
                        color: OrvikColors.cream, fontSize: 15.5,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
                  ]),
                ),
              ),
            ),
          );
        }),
        const Spacer(),
        if (pending > 0)
          Row(children: [
            const Icon(Icons.cloud_off_outlined, color: OrvikColors.lime, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(
                AppLocalizations.of(context).pendingSync(pending),
                style: const TextStyle(color: Color(0xFFC9D8B2), fontSize: 13))),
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
          Text(l10n.routeToday, style: const TextStyle(fontWeight: FontWeight.w700)),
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
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                itemCount: state.route.length,
                itemBuilder: (context, i) => _StopCard(
                    state: state, order: state.route[i], index: i,
                    last: i == state.route.length - 1),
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
          width: 40,
          child: Column(children: [
            Container(
              width: 32, height: 32, alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? OrvikColors.action : OrvikColors.surface,
                shape: BoxShape.circle,
                border: Border.all(
                    color: active ? OrvikColors.action : OrvikColors.line, width: 1.6),
              ),
              child: Text('${index + 1}',
                  style: tabular.copyWith(fontWeight: FontWeight.w700,
                      color: active ? Colors.white : OrvikColors.ink)),
            ),
            if (!last)
              Expanded(child: Container(width: 2, color: OrvikColors.line)),
          ]),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Material(
              color: OrvikColors.surface,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => OrderDetailScreen(state: state, order: order))),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: OrvikColors.line),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      PhotoThumb(
                          url: state.api.mediaUrl(order.clientPhoto), size: 46,
                          label: order.clientName),
                      const SizedBox(width: 12),
                      Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${order.scheduledTime} · ${order.code}',
                            style: tabular.copyWith(fontSize: 13,
                                color: OrvikColors.inkSoft, fontWeight: FontWeight.w600)),
                        Text(order.title, style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w700)),
                        Text(order.clientName, style: const TextStyle(
                            fontSize: 14.5, color: OrvikColors.inkSoft)),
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
                        const Icon(Icons.place_outlined, size: 17,
                            color: OrvikColors.action),
                        const SizedBox(width: 6),
                        Expanded(child: Text(order.effectiveAddress,
                            style: const TextStyle(fontSize: 14),
                            overflow: TextOverflow.ellipsis)),
                      ]),
                    ],
                    if (order.conflictNote != null) ...[
                      const SizedBox(height: 10),
                      Row(children: [
                        const Icon(Icons.warning_amber_outlined, size: 18,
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
