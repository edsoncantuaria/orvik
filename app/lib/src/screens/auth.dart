import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../api.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.state, required this.register});
  final AppState state;
  final bool register;
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _company = TextEditingController();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  late bool _register = widget.register;

  @override
  void dispose() {
    _company.dispose(); _name.dispose(); _email.dispose(); _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      if (_register) {
        await widget.state.register(
            _company.text, _name.text, _email.text, _password.text);
      } else {
        await widget.state.login(_email.text, _password.text);
      }
      if (mounted) Navigator.popUntil(context, (route) => route.isFirst);
    } on ApiException catch (e) {
      if (mounted) showToast(context, '${l10n.errorGeneric} (${e.code})', error: true);
    } on Exception {
      if (mounted) showToast(context, l10n.errorGeneric, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Orvik')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_register ? l10n.createAccount : l10n.loginTitle,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
              const SizedBox(height: 24),
              if (_register) ...[
                OrvikField(label: l10n.companyName, controller: _company),
                OrvikField(label: l10n.yourName, controller: _name),
              ],
              OrvikField(label: l10n.email, controller: _email,
                  keyboardType: TextInputType.emailAddress),
              OrvikField(label: l10n.password, controller: _password, obscure: true),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: OrvikButton(
                  label: _register ? l10n.startNow : l10n.enter,
                  icon: Icons.route_outlined,
                  onPressed: _busy ? null : _submit,
                ),
              ),
              const SizedBox(height: 14),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                TextButton(
                  onPressed: () => setState(() => _register = !_register),
                  child: Text(_register ? l10n.iHaveAccount : l10n.createAccount,
                      style: const TextStyle(color: OrvikColors.action,
                          fontWeight: FontWeight.w600)),
                ),
                if (!_register)
                  TextButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => RecoverScreen(state: widget.state))),
                    child: Text(l10n.forgotPassword,
                        style: const TextStyle(color: OrvikColors.action,
                            fontWeight: FontWeight.w600)),
                  ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}

class RecoverScreen extends StatefulWidget {
  const RecoverScreen({super.key, required this.state});
  final AppState state;
  @override
  State<RecoverScreen> createState() => _RecoverScreenState();
}

class _RecoverScreenState extends State<RecoverScreen> {
  final _email = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.recoverTitle)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n.recoverBody,
                  style: const TextStyle(fontSize: 16, color: OrvikColors.inkSoft)),
              const SizedBox(height: 22),
              OrvikField(label: l10n.email, controller: _email,
                  keyboardType: TextInputType.emailAddress),
              SizedBox(
                width: double.infinity,
                child: OrvikButton(
                  label: l10n.sendRecovery, icon: Icons.mail_outline,
                  onPressed: _busy
                      ? null
                      : () async {
                          setState(() => _busy = true);
                          try {
                            await widget.state.api.forgot(_email.text);
                            if (context.mounted) {
                              showToast(context, l10n.recoverySent);
                              Navigator.pop(context);
                            }
                          } on ApiException catch (e) {
                            if (context.mounted) {
                              showToast(context, '${l10n.errorGeneric} (${e.code})',
                                  error: true);
                            }
                          } finally {
                            if (mounted) setState(() => _busy = false);
                          }
                        },
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
