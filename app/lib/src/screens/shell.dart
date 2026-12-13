import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'billing.dart';
import 'clients.dart';
import 'order_detail.dart';
import 'order_form.dart';
import 'settings.dart';
import 'stock.dart';

/// App shell: olive bottom bar on the phone, olive rail on wide screens
/// (identity seal), the day route as list + detail on wide screens.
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
      (Icons.storefront_outlined, l10n.clients),
      (Icons.inventory_2_outlined, l10n.stock),
      (Icons.payments_outlined, l10n.billing),
      (Icons.settings_outlined, l10n.settings),
    ];
    final pages = [
      RouteScreen(state: widget.state),
      ClientsScreen(state: widget.state),
      StockScreen(state: widget.state),
      BillingScreen(state: widget.state),
      SettingsScreen(state: widget.state),
    ];
    final body = AnimatedSwitcher(
      duration: reducedMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      child: KeyedSubtree(key: ValueKey(_tab), child: pages[_tab]),
    );
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            _Rail(
              destinations: destinations,
              selected: _tab,
              company: widget.state.company?.name ?? 'Orvik',
              onSelect: (i) => setState(() => _tab = i),
            ),
            Expanded(child: body),
          ],
        ),
      );
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: destinations
            .map((d) => NavigationDestination(icon: Icon(d.$1), label: d.$2))
            .toList(),
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({
    required this.destinations,
    required this.selected,
    required this.company,
    required this.onSelect,
  });
  final List<(IconData, String)> destinations;
  final int selected;
  final String company;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      decoration: const BoxDecoration(
        color: OrvikColors.field,
        border: Border(right: BorderSide(color: OrvikColors.fieldLine)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              OrvikLogoMark(onDark: true),
              SizedBox(width: 10),
              Text(
                'Orvik',
                style: TextStyle(
                  color: OrvikColors.onField,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            company,
            style: const TextStyle(
              color: OrvikColors.onFieldSoft,
              fontSize: 13,
            ),
            overflow: TextOverflow.ellipsis,
          ),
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          d.$1,
                          size: 16,
                          color: active
                              ? OrvikColors.lime
                              : OrvikColors.onFieldSoft,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          d.$2,
                          style: TextStyle(
                            color: active
                                ? OrvikColors.onField
                                : OrvikColors.onFieldSoft,
                            fontSize: 13,
                            fontWeight: active
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          const Spacer(),
        ],
      ),
    );
  }
}

class RouteScreen extends StatefulWidget {
  const RouteScreen({super.key, required this.state});
  final AppState state;
  @override
  State<RouteScreen> createState() => _RouteScreenState();
}

class _RouteScreenState extends State<RouteScreen> {
  DateTime _day = DateTime.now();
  List<WorkOrder> _orders = [];
  bool _loading = false;

  bool get _isToday {
    final now = DateTime.now();
    return _day.year == now.year &&
        _day.month == now.month &&
        _day.day == now.day;
  }

  List<WorkOrder> get _visible => _isToday ? widget.state.route : _orders;

  Future<void> _loadDay() async {
    if (_isToday) return;
    setState(() => _loading = true);
    try {
      _orders = await widget.state.agendaFor(
        _day.toIso8601String().substring(0, 10),
      );
    } on Exception {
      _orders = [];
    }
    if (mounted) setState(() => _loading = false);
  }

  String get _dayLabel =>
      '${_day.day.toString().padLeft(2, '0')}/'
      '${_day.month.toString().padLeft(2, '0')}/${_day.year}';

  Future<void> _newOrder() async {
    await showNewOrder(context, widget.state);
    await _loadDay();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    final monday = _day.subtract(Duration(days: _day.weekday - 1));
    final now = DateTime.now();
    final orders = _visible;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.routeToday,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              _dayLabel,
              style: tabular.copyWith(fontSize: 13, color: OrvikColors.inkSoft),
            ),
          ],
        ),
        actions: [SyncBadgeButton(state: state)],
      ),
      body: Column(
        children: [
          // Seven-day selector: the old Agenda tab, now the date picker
          // inside the route. The chosen day feeds the same stop list.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Row(
              children: List.generate(7, (i) {
                final date = monday.add(Duration(days: i));
                final selected =
                    date.day == _day.day &&
                    date.month == _day.month &&
                    date.year == _day.year;
                final isToday =
                    date.day == now.day &&
                    date.month == now.month &&
                    date.year == now.year;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: InkWell(
                      onTap: () {
                        setState(() => _day = date);
                        _loadDay();
                      },
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: selected
                              ? OrvikColors.action
                              : OrvikColors.surface,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isToday && !selected
                                ? OrvikColors.action
                                : OrvikColors.line,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${date.day}',
                              style: tabular.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? Colors.white
                                    : OrvikColors.ink,
                              ),
                            ),
                            Text(
                              date.month.toString().padLeft(2, '0'),
                              style: tabular.copyWith(
                                fontSize: 12,
                                color: selected
                                    ? Colors.white70
                                    : OrvikColors.inkSoft,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: OrvikButton(
                label: l10n.newOrder,
                icon: Icons.add,
                onPressed: _newOrder,
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                if (_isToday) {
                  await state.refreshAll();
                } else {
                  await _loadDay();
                }
              },
              color: OrvikColors.action,
              child: _loading
                  ? ListView(
                      children: const [
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 44),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: OrvikColors.action,
                            ),
                          ),
                        ),
                      ],
                    )
                  : orders.isEmpty
                  ? ListView(
                      children: [
                        EmptyState(
                          icon: Icons.route_outlined,
                          message: _isToday
                              ? l10n.emptyRoute
                              : l10n.emptyDayOrders,
                          action: OrvikButton(
                            label: l10n.newOrder,
                            icon: Icons.add,
                            onPressed: _newOrder,
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                      itemCount: orders.length,
                      itemBuilder: (context, i) => _StopCard(
                        state: state,
                        order: orders[i],
                        index: i,
                        last: i == orders.length - 1,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StopCard extends StatelessWidget {
  const _StopCard({
    required this.state,
    required this.order,
    required this.index,
    required this.last,
  });
  final AppState state;
  final WorkOrder order;
  final int index;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final active = order.status == 'a_caminho' || order.status == 'em_execucao';
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: active ? OrvikColors.action : OrvikColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: active ? OrvikColors.action : OrvikColors.line,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: tabular.copyWith(
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.white : OrvikColors.ink,
                    ),
                  ),
                ),
                if (!last)
                  Expanded(child: Container(width: 1, color: OrvikColors.line)),
              ],
            ),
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
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          OrderDetailScreen(state: state, order: order),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: OrvikColors.line),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            PhotoThumb(
                              url: state.api.mediaUrl(order.clientPhoto),
                              size: 40,
                              label: order.clientName,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${order.scheduledTime} · ${order.code}',
                                    style: tabular.copyWith(
                                      fontSize: 13,
                                      color: OrvikColors.inkSoft,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    order.title,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    order.clientName,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: OrvikColors.inkSoft,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (MediaQuery.sizeOf(context).width >= 600)
                              StatusStamp(status: order.status, small: true),
                          ],
                        ),
                        if (MediaQuery.sizeOf(context).width < 600) ...[
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: StatusStamp(
                              status: order.status,
                              small: true,
                            ),
                          ),
                        ],
                        if (order.effectiveAddress.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(
                                Icons.place_outlined,
                                size: 16,
                                color: OrvikColors.inkSoft,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  order.effectiveAddress,
                                  style: const TextStyle(fontSize: 13),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (order.conflictNote != null) ...[
                          const SizedBox(height: 10),
                          Icon(
                            Icons.warning_amber_outlined,
                            size: 16,
                            color: OrvikColors.danger,
                            semanticLabel: AppLocalizations.of(context)
                                .conflictTitle,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
