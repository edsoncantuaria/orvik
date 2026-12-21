import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

/// App shell "quadro de despacho": charcoal top band with text
/// destinations on wide screens, own bottom bar on the phone (route
/// first). No numbered menu, no counters on navigation.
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
    // Cobranca e orcamento sao do gestor (a API devolve 403 ao tecnico).
    final manager = widget.state.user?.isManager ?? true;
    final destinations = [
      (Icons.route_outlined, l10n.routeToday),
      (Icons.storefront_outlined, l10n.clients),
      (Icons.inventory_2_outlined, l10n.stock),
      if (manager) (Icons.payments_outlined, l10n.billing),
      (Icons.settings_outlined, l10n.settings),
    ];
    final pages = [
      RouteScreen(state: widget.state),
      ClientsScreen(state: widget.state),
      StockScreen(state: widget.state),
      if (manager) BillingScreen(state: widget.state),
      SettingsScreen(state: widget.state),
    ];
    if (_tab >= pages.length) _tab = 0;
    final body = AnimatedSwitcher(
      duration: reducedMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      child: KeyedSubtree(key: ValueKey(_tab), child: pages[_tab]),
    );
    if (wide) {
      return Scaffold(
        body: Column(
          children: [
            _TopBand(
              company: widget.state.company?.name ?? 'Orvik',
              destinations: destinations,
              selected: _tab,
              state: widget.state,
              onSelect: (i) => setState(() => _tab = i),
            ),
            Expanded(child: body),
          ],
        ),
      );
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: _BottomBar(
        destinations: destinations,
        selected: _tab,
        onSelect: (i) => setState(() => _tab = i),
      ),
    );
  }
}

/// Faixa superior fina carvao: marca + destinos em texto (sem numeração,
/// sem contadores) + selo de sync. No web largo.
class _TopBand extends StatelessWidget {
  const _TopBand({
    required this.company,
    required this.destinations,
    required this.selected,
    required this.state,
    required this.onSelect,
  });
  final String company;
  final List<(IconData, String)> destinations;
  final int selected;
  final AppState state;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: OrvikColors.band,
        border: Border(bottom: BorderSide(color: OrvikColors.bandLine)),
      ),
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const OrvikLogoMark(onDark: true, size: 26),
          const SizedBox(width: 10),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Orvik',
                style: TextStyle(
                  color: OrvikColors.onBand,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  height: 1.0,
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 160),
                child: Text(
                  company,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: OrvikColors.onBandSoft,
                    fontSize: 11.5,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 26),
          Expanded(
            child: Row(
              children: destinations.indexed
                  .map((entry) => _TopDestination(
                        icon: entry.$2.$1,
                        label: entry.$2.$2,
                        active: entry.$1 == selected,
                        onTap: () => onSelect(entry.$1),
                      ))
                  .toList(),
            ),
          ),
          SyncBadgeButton(state: state),
        ],
      ),
    );
  }
}

class _TopDestination extends StatelessWidget {
  const _TopDestination({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = active ? OrvikColors.onBand : OrvikColors.onBandSoft;
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: Material(
          color: active ? OrvikColors.bandDeep : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border(
                  bottom: BorderSide(
                    color: active ? OrvikColors.actionMark : Colors.transparent,
                    width: 2.5,
                  ),
                ),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(icon, size: 16, color: fg),
                const SizedBox(width: 8),
                Text(label,
                    style: TextStyle(
                        color: fg,
                        fontSize: 13.5,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w400)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Barra inferior propria no celular: carvao, rota primeiro, faixa de
/// acao no item ativo. Alvos de 48px.
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.destinations,
    required this.selected,
    required this.onSelect,
  });
  final List<(IconData, String)> destinations;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: OrvikColors.band,
        border: Border(top: BorderSide(color: OrvikColors.bandLine)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: destinations.indexed
              .map((entry) => Expanded(
                    child: Semantics(
                      button: true,
                      selected: entry.$1 == selected,
                      label: entry.$2.$2,
                      child: InkWell(
                        onTap: () => onSelect(entry.$1),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 56),
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 26,
                                height: 3,
                                margin: const EdgeInsets.only(bottom: 4),
                                decoration: BoxDecoration(
                                  color: entry.$1 == selected
                                      ? OrvikColors.actionMark
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              Icon(
                                entry.$2.$1,
                                size: 19,
                                color: entry.$1 == selected
                                    ? OrvikColors.onBand
                                    : OrvikColors.onBandSoft,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                entry.$2.$2,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: entry.$1 == selected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: entry.$1 == selected
                                      ? OrvikColors.onBand
                                      : OrvikColors.onBandSoft,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ))
              .toList(),
        ),
      ),
    );
  }
}

/// Rota do dia: no celular, lista em ordem com a proxima parada em
/// destaque e acao primaria por estado; no web largo, quadro do dia em
/// colunas por tecnico (gestor) com ficha em inspetor colapsavel.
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
  String? _selectedId;
  bool _inspectorOpen = true;

  @override
  void initState() {
    super.initState();
    _restoreInspector();
  }

  Future<void> _restoreInspector() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _inspectorOpen = prefs.getBool('orvik_inspector') ?? true);
  }

  Future<void> _toggleInspector() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('orvik_inspector', !_inspectorOpen);
    if (mounted) setState(() => _inspectorOpen = !_inspectorOpen);
  }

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

  Future<void> _newOrder() async {
    await showNewOrder(context, widget.state);
    await _loadDay();
  }

  /// Acao primaria da OS pelo estado: A caminho, Iniciar, Retomar ou
  /// Concluir. Alvo 48px no campo.
  (String, IconData, String)? _nextAction(WorkOrder order) {
    final l10n = AppLocalizations.of(context);
    return switch (order.status) {
      'agendada' => (l10n.iAmOnTheWay, Icons.directions_car_outlined, 'a_caminho'),
      'a_caminho' => (l10n.iStarted, Icons.handyman_outlined, 'em_execucao'),
      'pausada' => (l10n.resume, Icons.play_arrow_outlined, 'em_execucao'),
      'em_execucao' => (l10n.iFinish, Icons.check_circle_outline, 'concluida'),
      _ => null,
    };
  }

  Future<void> _advance(WorkOrder order, String status) async {
    final l10n = AppLocalizations.of(context);
    final online = await widget.state.updateOrder(order, {'status': status});
    if (!mounted) return;
    final fresh = widget.state.route
        .firstWhere((o) => o.id == order.id, orElse: () => order);
    showToast(
      context,
      online ? l10n.syncedOk : l10n.savedOffline,
      nextStep: online
          ? (status == 'concluida' ? l10n.nextStepCharge : null)
          : l10n.nextStepSignalBack,
    );
    setState(() => _selectedId = fresh.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final monday = _day.subtract(Duration(days: _day.weekday - 1));
    final now = DateTime.now();
    final orders = _visible;
    final manager = state.user?.isManager ?? false;
    final selected =
        orders.where((o) => o.id == _selectedId).firstOrNull;
    final content = Column(
      children: [
        _DayStrip(
          day: _day,
          monday: monday,
          now: now,
          wide: wide,
          state: state,
          onSelect: (d) {
            setState(() => _day = d);
            _loadDay();
          },
          onNewOrder: _newOrder,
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
                ? ListView(children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 44),
                      child: Center(child: OrvikSpinner()),
                    ),
                  ])
                : orders.isEmpty
                    ? ListView(children: [
                        EmptyState(
                          icon: Icons.route_outlined,
                          message: _isToday ? l10n.emptyRoute : l10n.emptyDayOrders,
                          action: OrvikButton(
                            label: l10n.newOrder,
                            icon: Icons.add,
                            onPressed: _newOrder,
                          ),
                        ),
                      ])
                    : wide && manager
                        ? _DispatchBoard(
                            orders: orders,
                            selectedId: selected?.id,
                            onSelect: (id) => setState(() => _selectedId = id),
                          )
                        : _RouteList(
                            state: state,
                            orders: orders,
                            nextAction: _nextAction,
                            onAdvance: _advance,
                            onSelect: (id) {
                              if (wide) {
                                setState(() => _selectedId = id);
                              } else {
                                final target = orders
                                    .where((o) => o.id == id)
                                    .firstOrNull;
                                if (target == null) return;
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => OrderDetailScreen(
                                      state: state,
                                      order: target,
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
          ),
        ),
      ],
    );

    final body = Scaffold(
      appBar: AppBar(
        title: Text(
          wide && manager ? l10n.boardTitle : l10n.routeToday,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [SyncBadgeButton(state: state), const SizedBox(width: 8)],
      ),
      body: content,
    );

    if (!wide) return body;
    final inspectorVisible = _inspectorOpen && selected != null;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: body),
        if (_inspectorOpen)
          _InspectorPanel(
            state: state,
            order: selected,
            collapsed: !inspectorVisible,
            onToggle: _toggleInspector,
          )
        else
          _InspectorRail(onToggle: _toggleInspector),
      ],
    );
  }
}

/// Filete vertical para reabrir o inspetor recolhido.
class _InspectorRail extends StatelessWidget {
  const _InspectorRail({required this.onToggle});
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: 28,
      decoration: const BoxDecoration(
        color: OrvikColors.surface,
        border: Border(left: BorderSide(color: OrvikColors.line)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Semantics(
            button: true,
            label: l10n.inspectorHide,
            child: InkWell(
              onTap: onToggle,
              borderRadius: BorderRadius.circular(4),
              child: Container(
                width: 24,
                height: 44,
                alignment: Alignment.center,
                child: const Icon(Icons.chevron_left,
                    size: 18, color: OrvikColors.inkSoft),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Seletor de sete dias + Nova ordem, no topo da rota.
class _DayStrip extends StatelessWidget {
  const _DayStrip({
    required this.day,
    required this.monday,
    required this.now,
    required this.wide,
    required this.state,
    required this.onSelect,
    required this.onNewOrder,
  });
  final DateTime day;
  final DateTime monday;
  final DateTime now;
  final bool wide;
  final AppState state;
  final ValueChanged<DateTime> onSelect;
  final VoidCallback onNewOrder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final daysRow = Row(
      children: List.generate(7, (i) {
        final date = monday.add(Duration(days: i));
        final selected = date.day == day.day &&
            date.month == day.month &&
            date.year == day.year;
        final isToday = date.day == now.day &&
            date.month == now.month &&
            date.year == now.year;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.5),
            child: InkWell(
              onTap: () => onSelect(date),
              borderRadius: BorderRadius.circular(4),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: selected ? OrvikColors.band : OrvikColors.surface,
                  borderRadius: BorderRadius.circular(4),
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
                      maxLines: 1,
                      softWrap: false,
                      style: tabular.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color:
                            selected ? OrvikColors.onBand : OrvikColors.ink,
                      ),
                    ),
                    Text(
                      DateFormat.E(Localizations.localeOf(context).toString())
                          .format(date)
                          .replaceAll('.', ''),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.clip,
                      style: tabular.copyWith(
                        fontSize: 11,
                        color: selected
                            ? OrvikColors.onBandSoft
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
    );
    final newBtn = OrvikButton(
      label: l10n.newOrder,
      icon: Icons.add,
      onPressed: onNewOrder,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 14, 16, wide ? 12 : 8),
      child: wide
          ? Row(
              children: [
                Expanded(child: daysRow),
                const SizedBox(width: 12),
                newBtn,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                daysRow,
                const SizedBox(height: 10),
                newBtn,
              ],
            ),
    );
  }
}

/// Lista da rota no celular e para o tecnico: proximo atendimento em
/// destaque com faixa laranja e acao primaria por estado no cartao.
class _RouteList extends StatelessWidget {
  const _RouteList({
    required this.state,
    required this.orders,
    required this.nextAction,
    required this.onAdvance,
    required this.onSelect,
  });
  final AppState state;
  final List<WorkOrder> orders;
  final (String, IconData, String)? Function(WorkOrder) nextAction;
  final void Function(WorkOrder, String) onAdvance;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final nextIndex = orders
        .indexWhere((o) => o.status != 'concluida' && o.status != 'cancelada');
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      itemCount: orders.length,
      itemBuilder: (context, i) {
        final order = orders[i];
        final isNext = i == nextIndex;
        final action = nextAction(order);
        return _StopCard(
          state: state,
          order: order,
          isNext: isNext,
          nextLabel: isNext ? l10n.nextVisit : null,
          action: action,
          onAdvance: action == null ? null : () => onAdvance(order, action.$3),
          onTap: () => onSelect(order.id),
        );
      },
    );
  }
}

class _StopCard extends StatelessWidget {
  const _StopCard({
    required this.state,
    required this.order,
    required this.isNext,
    this.nextLabel,
    this.action,
    this.onAdvance,
    required this.onTap,
  });
  final AppState state;
  final WorkOrder order;
  final bool isNext;
  final String? nextLabel;
  final (String, IconData, String)? action;
  final VoidCallback? onAdvance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: OrvikColors.surface,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isNext ? OrvikColors.action : OrvikColors.line,
                width: isNext ? 1.25 : 1,
              ),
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
                    StatusChip(status: order.status, small: true),
                  ],
                ),
                if (nextLabel != null) ...[
                  const SizedBox(height: 8),
                  Row(children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: OrvikColors.action,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      nextLabel!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: OrvikColors.action,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ]),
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
                  Row(children: [
                    const Icon(
                      Icons.warning_amber_outlined,
                      size: 16,
                      color: OrvikColors.warn,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.conflictPending,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: OrvikColors.warn,
                        ),
                      ),
                    ),
                  ]),
                ],
                if (action != null) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OrvikButton(
                      label: action!.$1,
                      icon: action!.$2,
                      onPressed: onAdvance,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Quadro do dia no web largo para o gestor: colunas por tecnico, OS
/// como blocos de horario com cliente e faixa de estado. Tocar abre a
/// ficha no inspetor. Arrastar-remarcar fica na ficha (Remarcar).
class _DispatchBoard extends StatelessWidget {
  const _DispatchBoard({
    required this.orders,
    required this.selectedId,
    required this.onSelect,
  });
  final List<WorkOrder> orders;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  List<MapEntry<String?, List<WorkOrder>>> get _columns {
    final map = <String?, List<WorkOrder>>{};
    for (final order in orders) {
      map.putIfAbsent(order.technicianName, () => []).add(order);
    }
    return map.entries.toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final columns = _columns;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: 420),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, column) in columns.indexed) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: OrvikColors.surfaceAlt.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: OrvikColors.line),
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: OrvikColors.band,
                          child: Text(
                            (column.key ?? '?').isEmpty
                                ? '?'
                                : column.key![0].toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: OrvikColors.onBand,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            column.key == null || column.key!.isEmpty
                                ? l10n.unassigned
                                : column.key!,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '${column.value.length}',
                          style: tabular.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: OrvikColors.inkSoft,
                          ),
                        ),
                      ]),
                      const SizedBox(height: 10),
                      ...column.value.map(
                        (order) => _BoardBlock(
                          order: order,
                          selected: order.id == selectedId,
                          onTap: () => onSelect(order.id),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BoardBlock extends StatelessWidget {
  const _BoardBlock({required this.order, required this.selected, required this.onTap});
  final WorkOrder order;
  final bool selected;
  final VoidCallback onTap;

  Color get _edge => switch (order.status) {
        'a_caminho' || 'em_execucao' => OrvikColors.action,
        'concluida' => OrvikColors.ok,
        'pausada' => OrvikColors.warn,
        'cancelada' => OrvikColors.danger,
        _ => OrvikColors.lineStrong,
      };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: OrvikColors.surface,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: selected ? OrvikColors.action : OrvikColors.line,
                width: selected ? 1.25 : 1,
              ),
            ),
            child: Row(children: [
              Container(
                width: 3.5,
                height: 62,
                decoration: BoxDecoration(
                  color: _edge,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${order.scheduledTime} · ${order.code}',
                      style: tabular.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: OrvikColors.inkSoft,
                      ),
                    ),
                    Text(
                      order.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      order.clientName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12, color: OrvikColors.inkSoft),
                    ),
                    const SizedBox(height: 4),
                    StatusChip(status: order.status, small: true),
                  ],
                ),
              ),
              if (order.conflictNote != null)
                const Icon(Icons.warning_amber_outlined,
                    size: 15, color: OrvikColors.warn),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Inspetor lateral colapsavel da OS no web largo: ficha completa na
/// identidade, estado lembrado entre sessoes. Referencia de movimento:
/// transitions.dev "panel reveal" (free, inspecionado), reescrito com
/// tokens do produto e reduced-motion direto.
class _InspectorPanel extends StatelessWidget {
  const _InspectorPanel({
    required this.state,
    required this.order,
    required this.collapsed,
    required this.onToggle,
  });
  final AppState state;
  final WorkOrder? order;
  final bool collapsed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: 400,
      decoration: const BoxDecoration(
        color: OrvikColors.surface,
        border: Border(left: BorderSide(color: OrvikColors.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: const BoxDecoration(
              color: OrvikColors.band,
              border: Border(bottom: BorderSide(color: OrvikColors.bandLine)),
            ),
            child: Row(children: [
              const SizedBox(width: 4),
              const Icon(Icons.description_outlined,
                  size: 16, color: OrvikColors.onBandSoft),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  order == null
                      ? l10n.inspectorEmpty
                      : '${order!.code} · ${order!.scheduledTime}',
                  style: tabular.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: OrvikColors.onBand,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _BandIconButton(
                icon: Icons.chevron_right,
                tooltip: l10n.inspectorHide,
                onTap: onToggle,
              ),
            ]),
          ),
          Expanded(
            child: collapsed || order == null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.inspectorEmpty,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 13, color: OrvikColors.inkSoft),
                      ),
                    ),
                  )
                : OrderDetailBody(state: state, order: order!, inspector: true),
          ),
        ],
      ),
    );
  }
}

/// Botao de icone proprio da faixa carvao (44px de alvo).
class _BandIconButton extends StatelessWidget {
  const _BandIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          child: Icon(icon, size: 18, color: OrvikColors.onBandSoft),
        ),
      ),
    );
  }
}
