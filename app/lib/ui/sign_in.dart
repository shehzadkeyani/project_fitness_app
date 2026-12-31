import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../auth/auth_service.dart';
import '../config.dart';
import 'widgets.dart';

/// Email, then the code that was sent to it. With [fixedEmail], asks an
/// already known person to confirm it is still them.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.app, this.fixedEmail});
  final AppState app;
  final String? fixedEmail;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  late final _email = TextEditingController(text: widget.fixedEmail);
  final _code = TextEditingController();
  bool _sent = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on AuthProblem catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Something went wrong. Please try again.';
    }
    if (mounted) setState(() => _busy = false);
  }

  void _send() {
    final email = _email.text.trim().toLowerCase();
    if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)) {
      setState(() => _error = 'Enter your email address.');
      return;
    }
    _run(() async {
      await widget.app.auth.sendCode(email);
      _code.clear();
      _sent = true;
    });
  }

  void _verify() {
    if (_code.text.length < 6) {
      setState(() => _error = 'Enter the 6-digit code from the email.');
      return;
    }
    _run(() async {
      await widget.app.signIn(_email.text.trim().toLowerCase(), _code.text);
      if (mounted && widget.fixedEmail != null) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final again = widget.fixedEmail != null;
    return Scaffold(
      appBar: again ? AppBar(title: const Text('Sign in again')) : null,
      body: PageBody(
        maxWidth: 440,
        children: [
          if (!again) ...[
            const SizedBox(height: 48),
            Align(
              alignment: Alignment.centerLeft,
              child: Icon(
                Icons.self_improvement,
                size: 48,
                color: theme.colorScheme.primary,
              ),
            ),
            Text(appName, style: theme.textTheme.headlineMedium),
            Text(
              'Record your measurements, choose a goal and see how your body changes.',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
          ],
          if (!_sent) ...[
            TextField(
              key: const Key('email'),
              controller: _email,
              enabled: !again,
              autofillHints: const [AutofillHints.email],
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
              onSubmitted: (_) => _send(),
            ),
            FilledButton(
              onPressed: _busy ? null : _send,
              child: const Text('Email me a code'),
            ),
            if (!again)
              Text(
                'New here? This also creates your account. Free for 30 days, no card needed.',
                style: theme.textTheme.bodySmall,
              ),
            if (kIsWeb)
              Text(
                'This browser keeps a copy of your data until you sign out. On a computer that others use, always '
                'sign out when you finish.',
                style: theme.textTheme.bodySmall,
              ),
          ] else ...[
            Text('We sent a code to ${_email.text.trim()}.'),
            TextField(
              key: const Key('code'),
              controller: _code,
              autofocus: true,
              autofillHints: const [AutofillHints.oneTimeCode],
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              decoration: const InputDecoration(labelText: 'Code'),
              onSubmitted: (_) => _verify(),
            ),
            FilledButton(
              onPressed: _busy ? null : _verify,
              child: const Text('Sign in'),
            ),
            Wrap(
              children: [
                TextButton(
                  onPressed: _busy ? null : _send,
                  child: const Text('Send a new code'),
                ),
                if (!again)
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() => _sent = false),
                    child: const Text('Use another email'),
                  ),
              ],
            ),
          ],
          if (_error != null)
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
        ],
      ),
    );
  }
}
