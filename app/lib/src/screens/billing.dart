import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

/// Icone de acao da barra que abre folha propria de opcoes; nunca
/// PopupMenu cru do Material.
class _BandActionIcon extends StatelessWidget {
  const _BandActionIcon({
    required this.tooltip,
    required this.icon,
    required this.onPick,
    required this.options,
  });
  final String tooltip;
  final IconData icon;
  final ValueChanged<String> onPick;
  final List<(String, String, IconData)> options;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: InkWell(
        onTap: () async {
          final picked = await showActionSheet<String>(
            context,
            title: tooltip,
            actions: options,
          );
          if (picked != null) onPick(picked);
        },
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          child: Icon(icon, size: 19, color: OrvikColors.onBandSoft),
        ),
      ),
    );
  }
}

/// Quotes with a signed client-approval link, charges via Pix, Mercado
/// Pago or Stripe (1-12 installments, partial payments, receipt) and CSV
/// reports. Providers are configured on the server by env.
class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key, required this.state});
  final AppState state;
  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  int _tab = 0;
  AppState get state => widget.state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.billing,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          SyncBadgeButton(state: state),
          _BandActionIcon(
            tooltip: l10n.reports,
            icon: Icons.more_vert_outlined,
            onPick: (value) {
              final url = value == 'orders'
                  ? '${state.api.baseUrl}/api/reports/orders.csv'
                  : '${state.api.baseUrl}/api/reports/charges.csv';
              launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
            },
            options: [
              ('orders', l10n.downloadOrdersCsv, Icons.download_outlined),
              ('charges', l10n.downloadChargesCsv, Icons.download_outlined),
            ],
          ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
          child: SizedBox(
            width: double.infinity,
            child: OrvikTabs<int>(
              segments: [(0, l10n.quotes), (1, l10n.charges)],
              selected: _tab,
              onSelect: (value) => setState(() => _tab = value),
            ),
          ),
        ),
        Expanded(
          child: _tab == 0 ? _quotesTab(context) : _chargesTab(context),
        ),
      ]),
    );
  }

  Widget _quotesTab(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(padding: const EdgeInsets.only(bottom: 36), children: [
      SectionTitle(l10n.quotes, trailing: OrvikButton(
        label: l10n.newQuote, filled: false, icon: Icons.add,
        onPressed: () => _newQuote(context),
      )),
      if (state.quotes.isEmpty)
        EmptyState(
          icon: Icons.request_quote_outlined,
          message: l10n.emptyQuotes,
          action: OrvikButton(
            label: l10n.newQuote, icon: Icons.add,
            onPressed: () => _newQuote(context),
          ),
        ),
      ...state.quotes.map((quote) => _sheet(context,
            title: quote.title,
            subtitle: quote.clientName,
            trailing: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(money(quote.totalCents, state.localeCode),
                  style: tabular.copyWith(fontWeight: FontWeight.w600, fontSize: 13)),
              Text(quote.status, style: TextStyle(
                  color: quote.status == 'aprovado'
                      ? OrvikColors.ok
                      : OrvikColors.warn,
                  fontWeight: FontWeight.w600)),
            ]),
          )),
    ]);
  }

  Widget _chargesTab(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(padding: const EdgeInsets.only(bottom: 36), children: [
      SectionTitle(l10n.charges, trailing: OrvikButton(
        label: l10n.newCharge, filled: false, icon: Icons.add,
        onPressed: () => _newCharge(context),
      )),
      if (state.charges.isEmpty)
        EmptyState(
          icon: Icons.payments_outlined,
          message: l10n.emptyCharges,
          action: OrvikButton(
            label: l10n.newCharge, icon: Icons.add,
            onPressed: () => _newCharge(context),
          ),
        ),
      ...state.charges.map((charge) => _chargeCard(context, charge)),
    ]);
  }

  Widget _sheet(BuildContext context,
      {required String title, required String subtitle, required Widget trailing}) {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 0, 18, 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: OrvikColors.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: OrvikColors.line),
      ),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600)),
          Text(subtitle, style: const TextStyle(color: OrvikColors.inkSoft)),
        ])),
        trailing,
      ]),
    );
  }

  Widget _chargeCard(BuildContext context, Charge charge) {
    final l10n = AppLocalizations.of(context);
    final hasCheckout = charge.checkoutUrl != null;
    final cancelled = charge.status == 'cancelada';
    final canPay = charge.remainingCents > 0 && !cancelled;
    final primary = cancelled
        ? 'receipt'
        : hasCheckout ? 'checkout' : (canPay ? 'pay' : 'receipt');
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 0, 18, 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: OrvikColors.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: OrvikColors.line),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(charge.description.isEmpty ? l10n.charges : charge.description,
                style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600)),
            Text('${charge.clientName} · ${charge.method} · ${charge.installments}x',
                style: const TextStyle(color: OrvikColors.inkSoft)),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(money(charge.amountCents, state.localeCode),
                style: tabular.copyWith(fontWeight: FontWeight.w600, fontSize: 13)),
            Text(_chargeStatusLabel(l10n, charge.status), style: TextStyle(
                color: switch (charge.status) {
                  'paga' => OrvikColors.ok,
                  'cancelada' => OrvikColors.danger,
                  _ => OrvikColors.warn,
                },
                fontWeight: FontWeight.w600)),
          ]),
        ]),
        const SizedBox(height: 8),
        Text(l10n.paidOf(money(charge.paidCents, state.localeCode),
            money(charge.amountCents, state.localeCode)),
            style: tabular.copyWith(color: OrvikColors.inkSoft)),
        if (charge.pixPayload != null && !cancelled) ...[
          const SizedBox(height: 10),
          OrvikButton(
            label: l10n.copyPix, filled: false,
            icon: Icons.content_copy_outlined,
            onPressed: () async {
              await Clipboard.setData(
                  ClipboardData(text: charge.pixPayload!));
              if (context.mounted) showToast(context, l10n.pixCopied);
            },
          ),
        ],
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _primaryChargeAction(context, charge)),
          const SizedBox(width: 10),
          _BandActionIcon(
            tooltip: l10n.moreActions,
            icon: Icons.more_vert_outlined,
            onPick: (value) async {
              if (value == 'checkout' && charge.checkoutUrl != null) {
                await launchUrl(Uri.parse(charge.checkoutUrl!),
                    mode: LaunchMode.externalApplication);
              } else if (value == 'pay') {
                await _payPartial(context, charge);
              } else if (value == 'receipt') {
                await _showReceipt(context, charge);
              } else if (value == 'cancel') {
                await _cancelCharge(context, charge);
              }
            },
            options: [
              if (hasCheckout && !cancelled && primary != 'checkout')
                ('checkout', l10n.openCheckout, Icons.open_in_new_outlined),
              if (canPay && primary != 'pay')
                ('pay', l10n.payPartial, Icons.payments_outlined),
              if (primary != 'receipt')
                ('receipt', l10n.receipt, Icons.receipt_long_outlined),
              if (charge.status != 'paga' && !cancelled)
                ('cancel', l10n.cancelCharge, Icons.block_outlined),
            ],
          ),
        ]),
      ]),
    );
  }

  String _chargeStatusLabel(AppLocalizations l10n, String status) => switch (status) {
        'paga' => l10n.chargePaid,
        'parcial' => l10n.chargePartial,
        'cancelada' => l10n.chargeCancelled,
        _ => l10n.chargeOpen,
      };

  Future<void> _cancelCharge(BuildContext context, Charge charge) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showConfirm(context,
        title: l10n.cancelCharge, body: l10n.cancelChargeBody,
        confirmLabel: l10n.cancelCharge);
    if (!ok || !context.mounted) return;
    try {
      await state.api.post('/api/charges/${charge.id}/cancel', {});
      await state.refreshAll();
      if (context.mounted) showToast(context, l10n.chargeCancelledToast);
    } on Exception {
      if (context.mounted) showToast(context, l10n.errorGeneric, error: true);
    }
  }

  Widget _primaryChargeAction(BuildContext context, Charge charge) {
    final l10n = AppLocalizations.of(context);
    if (charge.checkoutUrl != null) {
      return SizedBox(
        width: double.infinity,
        child: OrvikButton(
          label: l10n.openCheckout, icon: Icons.open_in_new_outlined,
          onPressed: () => launchUrl(Uri.parse(charge.checkoutUrl!),
              mode: LaunchMode.externalApplication),
        ),
      );
    }
    if (charge.remainingCents > 0) {
      return SizedBox(
        width: double.infinity,
        child: OrvikButton(
          label: l10n.payPartial, filled: false,
          icon: Icons.payments_outlined,
          onPressed: () => _payPartial(context, charge),
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      child: OrvikButton(
        label: l10n.receipt, filled: false,
        icon: Icons.receipt_long_outlined,
        onPressed: () => _showReceipt(context, charge),
      ),
    );
  }

  Future<void> _showReceipt(BuildContext context, Charge charge) async {
    final l10n = AppLocalizations.of(context);
    final res = await state.api.get('/api/charges/${charge.id}/receipt');
    final receipt = res['receipt'] as Json;
    final payments = (receipt['payments'] as List?) ?? [];
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        backgroundColor: OrvikColors.surface,
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.receipt,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Text('${receipt['companyName']} → ${receipt['clientName']}'),
            Text(l10n.paidOf(money((receipt['paidCents'] as num).toInt(), state.localeCode),
                money((receipt['amountCents'] as num).toInt(), state.localeCode)),
                style: tabular),
            const Divider(height: 26),
            ...payments.map((p) {
              final payment = p as Json;
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(children: [
                  Expanded(child: Text('${payment['receiptCode']}',
                      style: tabular.copyWith(fontSize: 13))),
                  Text(money((payment['amountCents'] as num).toInt(), state.localeCode),
                      style: tabular),
                ]),
              );
            }),
            const SizedBox(height: 14),
            Align(alignment: Alignment.centerRight,
                child: OrvikButton(label: l10n.back, filled: false,
                    onPressed: () => Navigator.pop(ctx))),
          ]),
        ),
      ),
    );
  }

  Future<void> _payPartial(BuildContext context, Charge charge) async {
    final l10n = AppLocalizations.of(context);
    final amount = TextEditingController(
        text: (charge.remainingCents / 100).toStringAsFixed(2));
    await showModalBottomSheet<void>(
      context: context, isScrollControlled: true,
      backgroundColor: OrvikColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(8))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20,
              20 + MediaQuery.viewInsetsOf(ctx).bottom),
          child: Column(mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.payPartial,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 18),
            OrvikField(label: '${l10n.amount} (R\$)', controller: amount,
                keyboardType: const TextInputType.numberWithOptions(decimal: true)),
            SizedBox(width: double.infinity, child: OrvikButton(
              label: l10n.save, icon: Icons.payments_outlined,
              onPressed: () async {
                final value = double.tryParse(amount.text.replaceAll(',', '.')) ?? 0;
                await state.api.post('/api/charges/${charge.id}/payments',
                    {'amountCents': (value * 100).round(), 'method': 'manual'});
                await state.refreshAll();
                if (ctx.mounted) Navigator.pop(ctx);
              },
            )),
          ]),
        ),
      ),
    );
  }

  Future<void> _newQuote(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final title = TextEditingController();
    final itemLabel = TextEditingController();
    final itemPrice = TextEditingController(text: '0');
    Client? client = state.clients.firstOrNull;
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
                Text(l10n.newQuote,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                const SizedBox(height: 18),
                OrvikField(label: l10n.orderTitle, controller: title),
                InkWell(
                  onTap: () async {
                    final picked = await showSelector<Client>(ctx, title: l10n.clients,
                        options: state.clients.map((c) =>
                            (c, c.name, Icons.storefront_outlined)).toList());
                    if (picked != null) setState(() => client = picked);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: OrvikColors.line),
                    ),
                    child: Row(children: [
                      Expanded(child: Text(client?.name ?? l10n.select)),
                      const Icon(Icons.expand_more_outlined),
                    ]),
                  ),
                ),
                OrvikField(label: l10n.description, controller: itemLabel),
                OrvikField(label: '${l10n.amount} (R\$)', controller: itemPrice,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true)),
                SizedBox(width: double.infinity, child: OrvikButton(
                  label: l10n.save, icon: Icons.request_quote_outlined,
                  onPressed: client == null
                      ? null
                      : () async {
                          final price =
                              double.tryParse(itemPrice.text.replaceAll(',', '.')) ?? 0;
                          final res = await state.api.post('/api/quotes', {
                            'title': title.text, 'clientId': client!.id,
                            'items': [{
                              'label': itemLabel.text, 'quantity': 1,
                              'unitPriceCents': (price * 100).round(),
                            }],
                          });
                          await state.refreshAll();
                          if (!ctx.mounted) return;
                          Navigator.pop(ctx);
                          final url = res['approvalUrl'] as String? ?? '';
                          await Clipboard.setData(ClipboardData(text: url));
                          if (context.mounted) {
                            showToast(context, '${l10n.approvalLink}: $url');
                          }
                        },
                )),
              ]),
            ),
          ),
        );
      }),
    );
  }

  Future<void> _newCharge(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final description = TextEditingController();
    final amount = TextEditingController(text: '0');
    Client? client = state.clients.firstOrNull;
    var method = 'pix';
    var installments = 1;
    await showModalBottomSheet<void>(
      context: context, isScrollControlled: true,
      backgroundColor: OrvikColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(8))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setState) {
        Widget picker(String label, String value, VoidCallback onTap) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: OrvikColors.line),
                  ),
                  child: Row(children: [
                    Text('$label: ', style: const TextStyle(
                        fontWeight: FontWeight.w600, color: OrvikColors.inkSoft)),
                    Expanded(child: Text(value)),
                    const Icon(Icons.expand_more_outlined),
                  ]),
                ),
              ),
            );
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20,
                20 + MediaQuery.viewInsetsOf(ctx).bottom),
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.newCharge,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                const SizedBox(height: 18),
                OrvikField(label: l10n.description, controller: description),
                picker(l10n.client, client?.name ?? l10n.select, () async {
                  final picked = await showSelector<Client>(ctx, title: l10n.clients,
                      options: state.clients.map((c) =>
                          (c, c.name, Icons.storefront_outlined)).toList());
                  if (picked != null) setState(() => client = picked);
                }),
                OrvikField(label: '${l10n.amount} (R\$)', controller: amount,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true)),
                picker(l10n.method, method, () async {
                  final picked = await showSelector<String>(ctx, title: l10n.method,
                      options: [
                        ('pix', 'Pix', Icons.qr_code_2_outlined),
                        ('mercadopago', 'Mercado Pago', Icons.credit_card_outlined),
                        ('stripe', 'Stripe', Icons.credit_card_outlined),
                        ('manual', l10n.method, Icons.payments_outlined),
                      ]);
                  if (picked != null) setState(() => method = picked);
                }),
                picker(l10n.installments, '${installments}x', () async {
                  final picked = await showSelector<int>(ctx, title: l10n.installments,
                      options: List.generate(12, (i) =>
                          (i + 1, '${i + 1}x', Icons.credit_card_outlined)));
                  if (picked != null) setState(() => installments = picked);
                }),
                SizedBox(width: double.infinity, child: OrvikButton(
                  label: l10n.save, icon: Icons.payments_outlined,
                  onPressed: client == null
                      ? null
                      : () async {
                          final value =
                              double.tryParse(amount.text.replaceAll(',', '.')) ?? 0;
                          try {
                            await state.api.post('/api/charges', {
                              'clientId': client!.id,
                              'description': description.text,
                              'amountCents': (value * 100).round(),
                              'method': method, 'installments': installments,
                            });
                            await state.refreshAll();
                            if (ctx.mounted) Navigator.pop(ctx);
                          } on Exception {
                            if (ctx.mounted) showToast(ctx, l10n.errorGeneric, error: true);
                          }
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
