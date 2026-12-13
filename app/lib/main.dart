import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/semantics.dart';

import 'l10n/app_localizations.dart';
import 'src/screens/landing.dart';
import 'src/screens/shell.dart';
import 'src/store.dart';
import 'src/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Uri.base.queryParameters.containsKey('semantics')) {
    SemanticsBinding.instance.ensureSemantics();
  }
  final state = AppState();
  await state.restore();
  runApp(OrvikApp(state: state));
}

class OrvikApp extends StatelessWidget {
  const OrvikApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => MaterialApp(
        title: 'Orvik',
        debugShowCheckedModeBanner: false,
        theme: orvikTheme(),
        locale: Locale(state.localeCode),
        supportedLocales: const [Locale('en'), Locale('pt', 'BR'), Locale('es')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: state.signedIn
            ? ShellScreen(state: state)
            : LandingScreen(state: state),
      ),
    );
  }
}
