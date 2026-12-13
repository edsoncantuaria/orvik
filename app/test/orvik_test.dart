import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orvik/l10n/app_localizations.dart';
import 'package:orvik/main.dart';
import 'package:orvik/src/models.dart';
import 'package:orvik/src/store.dart';
import 'package:orvik/src/theme.dart';
import 'package:orvik/src/widgets.dart';

void main() {
  test('money formats per locale with tabular intent', () {
    expect(money(12345, 'pt'), 'R\$ 123,45');
    expect(money(12345, 'en'), 'R\$ 123.45');
  });

  test('work order parses server payload and totals parts', () {
    final order = WorkOrder.fromJson({
      'id': 'o1', 'code': 'OS-0001', 'clientId': 'c1', 'title': 'Preventiva',
      'status': 'a_caminho', 'scheduledDate': '2026-12-12', 'scheduledTime': '08:00',
      'clientName': 'Padaria', 'version': 3,
      'checklist': [
        {'id': 'i1', 'label': 'Energia', 'done': 1},
      ],
      'parts': [
        {'partId': 'p1', 'partName': 'Filtro', 'quantity': 2, 'unitPriceCents': 4590},
      ],
    });
    expect(order.status, 'a_caminho');
    expect(order.checklist.single.done, isTrue);
    expect(order.partsTotalCents, 9180);
    expect(WorkOrder.fromJson(order.toJson()).code, 'OS-0001');
  });

  test('mutation round-trips for the offline queue', () {
    final mutation = Mutation(
      id: 'm1', type: 'work_order.update', entityId: 'o1', baseVersion: 2,
      payload: {'status': 'concluida'},
    );
    final restored = Mutation.fromJson(mutation.toJson());
    expect(restored.baseVersion, 2);
    expect(restored.payload['status'], 'concluida');
  });

  testWidgets('landing shows route sheet and neutral actions in pt-BR',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final state = AppState()..localeCode = 'pt';
    await tester.pumpWidget(OrvikApp(state: state));
    await tester.pumpAndSettle();
    expect(find.text('Orvik'), findsOneWidget);
    // Primary CTA repeats on the closing band; at least one must exist.
    expect(find.text('Montar a rota do dia'), findsWidgets);
    expect(find.text('Rota de hoje'), findsOneWidget);
    expect(find.text('Padaria Trigo Real'), findsOneWidget);
  });

  testWidgets('status chip carries dot and label, never color alone',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: StatusStamp(status: 'concluida')),
    ));
    await tester.pumpAndSettle();
    // The stamp carries the uppercase word with tracking (identity rule),
    // so the label reads DONE, never color alone.
    expect(find.text('DONE'), findsOneWidget);
    expect(find.byType(Container), findsWidgets);
  });

  testWidgets('selector sheet is an own component with options', (tester) async {
    String? picked;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('pt', 'BR'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(builder: (context) => OrvikButton(
              label: 'Abrir',
              onPressed: () async {
                picked = await showSelector<String>(context, title: 'Método',
                    options: [('pix', 'Pix', Icons.qr_code_2_outlined)]);
              },
            )),
      ),
    ));
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Pix'), findsOneWidget);
    await tester.tap(find.text('Pix'));
    await tester.pumpAndSettle();
    expect(picked, 'pix');
  });
}
