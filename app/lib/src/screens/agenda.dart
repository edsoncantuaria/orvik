import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'order_detail.dart';
import 'order_form.dart';

/// Week agenda: seven day columns on wide screens, day list on the phone.
/// The chosen day feeds the route; ordering stays by route position.
class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key, required this.state});
  final AppState state;
  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  DateTime _day = DateTime.now();
  List<WorkOrder> _orders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _orders = await widget.state
          .agendaFor(_day.toIso8601String().substring(0, 10));
    } on Exception {
      _orders = [];
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final monday = _day.subtract(Duration(days: _day.weekday - 1));
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.agenda, style: const TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            tooltip: l10n.newOrder,
            icon: const Icon(Icons.add),
            onPressed: () => showNewOrder(context, widget.state),
          ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
          child: Row(
            children: List.generate(7, (i) {
              final date = monday.add(Duration(days: i));
              final selected = date.day == _day.day && date.month == _day.month;
              final isToday = date.day == DateTime.now().day &&
                  date.month == DateTime.now().month;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: InkWell(
                    onTap: () {
                      setState(() => _day = date);
                      _load();
                    },
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? OrvikColors.action : OrvikColors.surface,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: isToday && !selected
                                ? OrvikColors.action
                                : OrvikColors.line),
                      ),
                      child: Column(children: [
                        Text('${date.day}',
                            style: tabular.copyWith(
                                fontSize: 14, fontWeight: FontWeight.w600,
                                color: selected ? Colors.white : OrvikColors.ink)),
                        Text(date.month.toString().padLeft(2, '0'),
                            style: tabular.copyWith(
                                fontSize: 12,
                                color: selected
                                    ? Colors.white70
                                    : OrvikColors.inkSoft)),
                      ]),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: OrvikColors.action))
              : _orders.isEmpty
                  ? EmptyState(icon: Icons.calendar_month_outlined,
                      message: l10n.emptyRoute)
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
                      itemCount: _orders.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final order = _orders[i];
                        return Material(
                          color: OrvikColors.surface,
                          borderRadius: BorderRadius.circular(6),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () => Navigator.push(context, MaterialPageRoute(
                                builder: (_) => OrderDetailScreen(
                                    state: widget.state, order: order))),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: OrvikColors.line),
                              ),
                              child: Row(children: [
                                Text(order.scheduledTime,
                                    style: tabular.copyWith(
                                        fontWeight: FontWeight.w600, fontSize: 13)),
                                const SizedBox(width: 14),
                                Expanded(child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(order.title, style: const TextStyle(
                                          fontSize: 13, fontWeight: FontWeight.w600)),
                                      Text(order.clientName, style: const TextStyle(
                                          color: OrvikColors.inkSoft)),
                                    ])),
                                StatusStamp(status: order.status, small: true),
                              ]),
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ]),
    );
  }
}
