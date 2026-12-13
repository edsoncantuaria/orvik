import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key, required this.state});
  final AppState state;
  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  String _query = '';
  bool _lowOnly = false;
  AppState get state => widget.state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.stock,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        actions: [SyncBadgeButton(state: state)],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _newPart(context),
        backgroundColor: OrvikColors.action,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        icon: const Icon(Icons.add),
        label: Text(l10n.newPart),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
          child: TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: l10n.searchParts,
              prefixIcon: const Icon(Icons.search_outlined, size: 18),
              filled: true,
              fillColor: OrvikColors.surface,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide:
                      const BorderSide(color: OrvikColors.lineStrong)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(
                      color: OrvikColors.action, width: 1.5)),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
          child: Row(children: [
            FilterChip(
              label: Text(l10n.lowStock),
              selected: _lowOnly,
              onSelected: (value) => setState(() => _lowOnly = value),
            ),
          ]),
        ),
        Expanded(
          child: _filtered.isEmpty
              ? EmptyState(
                  icon: Icons.inventory_2_outlined,
                  message: _query.isEmpty && !_lowOnly
                      ? l10n.emptyStock
                      : l10n.noResults,
                  action: _query.isEmpty && !_lowOnly
                      ? OrvikButton(
                          label: l10n.newPart, icon: Icons.add,
                          onPressed: () => _newPart(context))
                      : null,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 90),
                  itemCount: _filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final part = _filtered[i];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: OrvikColors.surface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: OrvikColors.line),
                  ),
                  child: Row(children: [
                    InkWell(
                      onTap: () async {
                        final file = await pickPhoto(context);
                        if (file == null) return;
                        await state.api.uploadPhoto('/api/parts/${part.id}/photo',
                            await file.readAsBytes(), file.name);
                        await state.refreshAll();
                      },
                      child: PhotoThumb(url: state.api.mediaUrl(part.photoPath),
                          size: 52, label: part.name),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(part.name, style: const TextStyle(
                          fontSize: 16.5, fontWeight: FontWeight.w600)),
                      Text('${part.sku} · ${money(part.priceCents, state.localeCode)}',
                          style: tabular.copyWith(color: OrvikColors.inkSoft)),
                      if (part.low)
                        Row(children: [
                          const Icon(Icons.warning_amber_outlined,
                              size: 16, color: OrvikColors.warn),
                          const SizedBox(width: 5),
                          Text(l10n.lowStock, style: const TextStyle(
                              color: OrvikColors.warn, fontWeight: FontWeight.w600)),
                        ]),
                    ])),
                    Column(children: [
                      Text('${part.stock}',
                          style: tabular.copyWith(
                              fontSize: 20, fontWeight: FontWeight.w600,
                              color: part.low ? OrvikColors.warn : OrvikColors.ink)),
                      Text(l10n.stockQty, style: const TextStyle(
                          fontSize: 12, color: OrvikColors.inkSoft)),
                    ]),
                    const SizedBox(width: 6),
                    Column(children: [
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline,
                            color: OrvikColors.action),
                        onPressed: () async {
                          await state.api
                              .post('/api/parts/${part.id}/stock', {'delta': 1});
                          await state.refreshAll();
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline,
                            color: OrvikColors.inkSoft),
                        onPressed: () async {
                          await state.api
                              .post('/api/parts/${part.id}/stock', {'delta': -1});
                          await state.refreshAll();
                        },
                      ),
                    ]),
                  ]),
                );
              },
              ),
        ),
      ]),
    );
  }

  List<Part> get _filtered {
    final q = _query.trim().toLowerCase();
    return state.parts
        .where((p) =>
            (!_lowOnly || p.low) &&
            (q.isEmpty ||
                p.name.toLowerCase().contains(q) ||
                p.sku.toLowerCase().contains(q)))
        .toList();
  }

  Future<void> _newPart(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController();
    final sku = TextEditingController();
    final stock = TextEditingController(text: '0');
    final minStock = TextEditingController(text: '1');
    final price = TextEditingController(text: '0');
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
              Text(l10n.newPart,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
              const SizedBox(height: 18),
              OrvikField(label: l10n.parts, controller: name),
              OrvikField(label: l10n.sku, controller: sku),
              Row(children: [
                Expanded(child: OrvikField(label: l10n.stockQty, controller: stock,
                    keyboardType: TextInputType.number)),
                const SizedBox(width: 14),
                Expanded(child: OrvikField(label: l10n.minStock, controller: minStock,
                    keyboardType: TextInputType.number)),
              ]),
              OrvikField(label: '${l10n.price} (R\$)', controller: price,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true)),
              SizedBox(width: double.infinity, child: OrvikButton(
                label: l10n.save, icon: Icons.inventory_2_outlined,
                onPressed: () async {
                  final priceValue =
                      double.tryParse(price.text.replaceAll(',', '.')) ?? 0;
                  await state.api.post('/api/parts', {
                    'name': name.text, 'sku': sku.text,
                    'stock': int.tryParse(stock.text) ?? 0,
                    'minStock': int.tryParse(minStock.text) ?? 0,
                    'priceCents': (priceValue * 100).round(),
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
