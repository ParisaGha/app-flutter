import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:prove_it/features/account/data/party_account.dart';
import 'package:prove_it/features/account/domain/account_models.dart';
import 'package:prove_it/features/monetization/data/party_store.dart';

/// Decides what a user sees at app start (Gatekeeper):
/// sign-in, e-mail verification, profile creation or the [home] screen.
///
/// Without a Firebase configuration debug builds open [home] directly.
class AccountGate extends StatelessWidget {
  const AccountGate({super.key, required this.isGerman, required this.home});
  final bool isGerman;
  final Widget home;

  @override
  Widget build(BuildContext context) {
    if (PartyAccount.client == null) {
      if (!kReleaseMode) return home;
      return Scaffold(
        body: Center(
          child: Text(
            isGerman
                ? 'Die Anmeldung ist in dieser Version noch nicht eingerichtet.'
                : 'Sign-in has not been configured for this build.',
          ),
        ),
      );
    }
    return StreamBuilder<User?>(
      stream: PartyAccount.auth.idTokenChanges(),
      initialData: PartyAccount.auth.currentUser,
      builder: (_, snapshot) {
        final user = snapshot.data;
        if (user == null) return _CredentialsScreen(isGerman: isGerman);
        if (!user.emailVerified) return _VerifyEmail(isGerman: isGerman);
        return _ProfileGate(
          key: ValueKey(user.uid),
          isGerman: isGerman,
          home: home,
          user: user,
        );
      },
    );
  }
}

class _VerifyEmail extends StatefulWidget {
  const _VerifyEmail({required this.isGerman});
  final bool isGerman;
  @override
  State<_VerifyEmail> createState() => _VerifyEmailState();
}

class _VerifyEmailState extends State<_VerifyEmail> {
  bool _busy = false;
  String? _message;
  String _t(String de, String en) => widget.isGerman ? de : en;

  Future<void> _refresh({bool resend = false}) async {
    setState(() => _busy = true);
    try {
      final user = PartyAccount.auth.currentUser!;
      if (resend) {
        await user.sendEmailVerification();
        if (mounted) {
          setState(() => _message = _t('E-Mail gesendet.', 'Email sent.'));
        }
      } else {
        await user.reload();
        await PartyAccount.auth.currentUser?.getIdToken(true);
        if (mounted) {
          setState(
            () => _message = _t(
              'Bestätigung noch ausstehend.',
              'Verification is still pending.',
            ),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _message = _t('Bitte versuche es erneut.', 'Please try again.'),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('PROVE IT!')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          _t(
            'Bestätige deine E-Mail über den Link und komm dann zurück.',
            'Open the email verification link, then come back.',
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _refresh,
          child: Text(_t('Bestätigung prüfen', 'Check verification')),
        ),
        TextButton(
          onPressed: _busy ? null : () => _refresh(resend: true),
          child: Text(_t('E-Mail erneut senden', 'Resend email')),
        ),
        TextButton(
          onPressed: _busy ? null : PartyAccount.auth.signOut,
          child: Text(_t('Abmelden', 'Sign out')),
        ),
        if (_message != null) Text(_message!),
      ],
    ),
  );
}

class _ProfileGate extends StatefulWidget {
  const _ProfileGate({
    super.key,
    required this.isGerman,
    required this.home,
    required this.user,
  });
  final bool isGerman;
  final Widget home;
  final User user;

  @override
  State<_ProfileGate> createState() => _ProfileGateState();
}

class _ProfileGateState extends State<_ProfileGate> {
  late Future<String?> _profile = PartyAccount.username();
  late final _username = TextEditingController(
    text: widget.user.displayName ?? '',
  );
  bool _busy = false;
  String? _error;
  String _t(String de, String en) => widget.isGerman ? de : en;

  @override
  void initState() {
    super.initState();
    PartyStore.connect(widget.user.uid);
    PartyAccount.syncRounds();
  }

  @override
  void dispose() {
    _username.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _username.text.trim().toLowerCase();
    if (!validUsername(name)) {
      setState(
        () => _error = _t(
          '3–24 Zeichen: a–z, 0–9 oder _',
          '3–24 characters: a–z, 0–9 or _',
        ),
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await PartyAccount.createProfile(name);
      if (mounted) setState(() => _profile = Future.value(name));
    } catch (error) {
      final taken = error is UsernameTaken;
      if (mounted) {
        setState(
          () => _error = taken
              ? _t('Der Benutzername ist vergeben.', 'That username is taken.')
              : _t(
                  'Profil konnte nicht gespeichert werden.',
                  'Could not save profile.',
                ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<String?>(
    future: _profile,
    builder: (_, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (snapshot.hasData) return widget.home;
      return Scaffold(
        appBar: AppBar(title: Text(_t('Dein Profil', 'Your profile'))),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (snapshot.hasError)
              FilledButton(
                onPressed: () =>
                    setState(() => _profile = PartyAccount.username()),
                child: Text(_t('Erneut laden', 'Try again')),
              )
            else ...[
              TextField(
                controller: _username,
                decoration: InputDecoration(
                  labelText: _t('Benutzername', 'Username'),
                  errorText: _error,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: Text(_t('Profil erstellen', 'Create profile')),
              ),
            ],
            TextButton(
              onPressed: _busy ? null : PartyAccount.auth.signOut,
              child: Text(_t('Abmelden', 'Sign out')),
            ),
          ],
        ),
      );
    },
  );
}

class _CredentialsScreen extends StatefulWidget {
  const _CredentialsScreen({required this.isGerman});
  final bool isGerman;
  @override
  State<_CredentialsScreen> createState() => _CredentialsScreenState();
}

class _CredentialsScreenState extends State<_CredentialsScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _username = TextEditingController();
  bool _register = false;
  bool _busy = false;
  String? _message;
  String _t(String de, String en) => widget.isGerman ? de : en;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _username.dispose();
    super.dispose();
  }

  Future<void> _submit({bool reset = false}) async {
    final email = _email.text.trim();
    final password = _password.text;
    final name = _username.text.trim().toLowerCase();
    if (!email.contains('@') ||
        (!reset && password.isEmpty) ||
        (_register &&
            !reset &&
            (password.length < 8 || !validUsername(name)))) {
      setState(
        () => _message = _t(
          'Prüfe E-Mail und Passwort. Bei der Registrierung braucht das Passwort mindestens 8 Zeichen und der Benutzername 3–24 Zeichen (a–z, 0–9, _).',
          'Check your email and password. Registration requires at least 8 password characters and a 3–24 character username (a–z, 0–9, _).',
        ),
      );
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final auth = PartyAccount.auth;
      if (reset) {
        await auth.sendPasswordResetEmail(email: email);
        if (mounted) {
          setState(
            () => _message = _t(
              'Prüfe dein E-Mail-Postfach.',
              'Check your inbox.',
            ),
          );
        }
      } else if (_register) {
        final credential = await auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        await credential.user!.updateDisplayName(name);
        await credential.user!.sendEmailVerification();
      } else {
        await auth.signInWithEmailAndPassword(email: email, password: password);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _message = _t(
            'Das hat nicht geklappt. Prüfe deine Eingaben und die Verbindung.',
            'Could not continue. Check your details and connection.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = _register
        ? _t('Konto erstellen', 'Create account')
        : _t('Anmelden', 'Sign in');
    return Scaffold(
      appBar: AppBar(title: const Text('PROVE IT!')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(label, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 18),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(labelText: _t('E-Mail', 'Email')),
          ),
          if (_register)
            TextField(
              controller: _username,
              decoration: InputDecoration(
                labelText: _t('Benutzername', 'Username'),
              ),
            ),
          TextField(
            controller: _password,
            obscureText: true,
            decoration: InputDecoration(labelText: _t('Passwort', 'Password')),
          ),
          const SizedBox(height: 18),
          FilledButton(onPressed: _busy ? null : _submit, child: Text(label)),
          TextButton(
            onPressed: _busy
                ? null
                : () => setState(() {
                    _register = !_register;
                    _message = null;
                  }),
            child: Text(
              _register
                  ? _t(
                      'Schon ein Konto? Anmelden',
                      'Already registered? Sign in',
                    )
                  : _t('Konto erstellen', 'Create account'),
            ),
          ),
          if (!_register)
            TextButton(
              onPressed: _busy ? null : () => _submit(reset: true),
              child: Text(_t('Passwort vergessen?', 'Forgot password?')),
            ),
          if (_message != null) Text(_message!),
        ],
      ),
    );
  }
}
