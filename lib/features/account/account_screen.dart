import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/utils/date_text.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/common.dart';
import '../../data/repositories/providers.dart';
import '../../data/store/json_store.dart';
import '../../data/sync/http_sync_backend.dart';

/// Sign in / create an account on the Kalindar server, and manage it.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  late final _server = TextEditingController(text: defaultServerUrl());
  bool _register = false;
  bool _busy = false;
  bool _obscure = true;
  bool _editServer = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    _server.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final account = ref.watch(accountProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.account)),
      body: account == null ? _signInForm(context) : _signedIn(context, account),
    );
  }

  // ---- signed out ------------------------------------------------------------
  Widget _signInForm(BuildContext context) {
    final l = context.l10n;
    final showServer = defaultServerUrl().isEmpty || _editServer;
    return AutofillGroup(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const Center(child: BrandLogo(size: 88)),
          const SizedBox(height: 12),
          Text(l.accountIntro, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 20),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l.signIn), icon: const Icon(Icons.login)),
              ButtonSegment(value: true, label: Text(l.createAccount), icon: const Icon(Icons.person_add_alt)),
            ],
            selected: {_register},
            onSelectionChanged: (s) => setState(() {
              _register = s.first;
              _error = null;
            }),
          ),
          const SizedBox(height: 16),
          if (_register) ...[
            TextField(
              controller: _name,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              decoration: InputDecoration(labelText: l.yourName, prefixIcon: const Icon(Icons.badge_outlined)),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textDirection: TextDirection.ltr,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(labelText: l.email, prefixIcon: const Icon(Icons.alternate_email)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: _obscure,
            textDirection: TextDirection.ltr,
            autofillHints: [_register ? AutofillHints.newPassword : AutofillHints.password],
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: l.password,
              helperText: _register ? l.passwordRule : null,
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (showServer)
            TextField(
              controller: _server,
              keyboardType: TextInputType.url,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: l.serverAddress,
                hintText: 'https://takvim.example.com',
                prefixIcon: const Icon(Icons.dns_outlined),
              ),
            )
          else
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => setState(() => _editServer = true),
                icon: const Icon(Icons.dns_outlined, size: 18),
                label: Text('${l.serverAddress}: ${Uri.tryParse(_server.text)?.host ?? _server.text}'),
              ),
            ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _submit,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            child: _busy
                ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.4))
                : Text(_register ? l.createAccount : l.signIn),
          ),
          const SizedBox(height: 16),
          Text(l.privacyNote, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  String _message(AccountException e) {
    final l = context.l10n;
    return switch (e.code) {
      'invalid_credentials' => l.errInvalidCredentials,
      'email_taken' => l.errEmailTaken,
      'weak_password' => l.errWeakPassword,
      'invalid_email' => l.errInvalidEmail,
      'registration_closed' => l.errRegistrationClosed,
      'too_many_requests' => l.errTooMany,
      _ => l.errNetwork,
    };
  }

  Future<void> _submit() async {
    final l = context.l10n;
    final email = _email.text.trim();
    final password = _password.text;
    final server = normalizeServerUrl(_server.text);
    if (!email.contains('@')) return setState(() => _error = l.errInvalidEmail);
    if (password.length < 8) return setState(() => _error = l.errWeakPassword);
    if (server.isEmpty) return setState(() => _error = l.errNetwork);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final api = AccountApi(server);
      final session = _register
          ? await api.register(email: email, password: password, name: _name.text.trim())
          : await api.login(email: email, password: password);
      await _adopt(server, session);
    } on AccountException catch (e) {
      if (mounted) setState(() => _error = _message(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool get _hasLocalData => [
        ref.read(eventsProvider),
        ref.read(tasksProvider),
        ref.read(goalsProvider),
        ref.read(habitsProvider),
        ref.read(calendarsProvider),
        ref.read(journalProvider),
      ].any((c) => c.isNotEmpty);

  Future<void> _adopt(String server, Session session) async {
    final ledger = ref.read(syncLedgerProvider);
    var replace = false;
    if (session.hasData && _hasLocalData && mounted) {
      final l = context.l10n;
      final choice = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (d) => AlertDialog(
          icon: const Icon(Icons.cloud_sync_outlined),
          title: Text(l.existingDataTitle),
          content: Text(l.existingDataBody),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.mergeData)),
            FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(l.useAccountData)),
          ],
        ),
      );
      replace = choice ?? false;
    }
    await ledger.reset();
    if (replace) {
      // Wipe the device copy (without creating tombstones) and take the account's data.
      final store = ref.read(jsonStoreProvider);
      for (final c in HiveJsonStore.collections) {
        for (final r in store.readAll(c)) {
          await store.remove(c, r['id'] as String);
        }
      }
      ref.read(syncProvider.notifier).reloadAll();
    } else {
      await ledger.markEverythingDirty();
    }
    await ref.read(accountProvider.notifier).set(
          Account(server: server, token: session.token, email: session.email, name: session.name),
        );
    Haptics.success();
    await ref.read(syncProvider.notifier).syncNow();
  }

  // ---- signed in --------------------------------------------------------------
  Widget _signedIn(BuildContext context, Account account) {
    final l = context.l10n;
    final dt = DateText.of(context);
    final sync = ref.watch(syncProvider);
    final scheme = Theme.of(context).colorScheme;
    final status = switch (sync.problem) {
      SyncProblem.offline => l.syncOffline,
      SyncProblem.signedOut => l.sessionExpired,
      SyncProblem.none => sync.lastSynced == null ? l.neverSynced : l.lastSynced(dt.time(sync.lastSynced!)),
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: scheme.primaryContainer,
                child: Text(
                  (account.name.isNotEmpty ? account.name : account.email).characters.first.toUpperCase(),
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: scheme.onPrimaryContainer),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (account.name.isNotEmpty)
                    Text(account.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  Text(account.email, textDirection: TextDirection.ltr),
                  Text(Uri.tryParse(account.server)?.host ?? account.server,
                      textDirection: TextDirection.ltr, style: Theme.of(context).textTheme.bodySmall),
                ]),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: sync.syncing
                ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2))
                : Icon(sync.problem == SyncProblem.offline ? Icons.cloud_off_outlined : Icons.cloud_done_outlined),
            title: Text(status),
            trailing: FilledButton.tonal(
              onPressed: sync.syncing ? null : () => _syncNow(context),
              child: Text(l.syncNow),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(children: [
            ListTile(
              leading: const Icon(Icons.password_outlined),
              title: Text(l.changePassword),
              onTap: () => _changePassword(context, account),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(l.signOut),
              onTap: () async {
                await ref.read(syncProvider.notifier).syncNow();
                await ref.read(syncLedgerProvider).reset();
                await ref.read(accountProvider.notifier).set(null);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_forever_outlined, color: scheme.error),
              title: Text(l.deleteAccount, style: TextStyle(color: scheme.error)),
              onTap: () => _deleteAccount(context, account),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Text(l.privacyNote, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Future<void> _syncNow(BuildContext context) async {
    final l = context.l10n;
    final n = await ref.read(syncProvider.notifier).syncNow();
    if (!context.mounted) return;
    final problem = ref.read(syncProvider).problem;
    final text = switch (problem) {
      SyncProblem.offline => l.syncOffline,
      SyncProblem.signedOut => l.sessionExpired,
      SyncProblem.none => n == 0 ? l.syncUpToDate : l.syncUpdates(n),
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<String?> _askPasswords(BuildContext context, {required String title, bool withNew = false, String? body}) async {
    final l = context.l10n;
    final current = TextEditingController();
    final fresh = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(title),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (body != null) ...[Text(body), const SizedBox(height: 12)],
          TextField(
            controller: current,
            obscureText: true,
            autofocus: true,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: withNew ? l.currentPassword : l.password),
          ),
          if (withNew)
            TextField(
              controller: fresh,
              obscureText: true,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(labelText: l.newPassword, helperText: l.passwordRule),
            ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(title)),
        ],
      ),
    );
    if (ok != true) return null;
    return withNew ? '${current.text}\u0000${fresh.text}' : current.text;
  }

  Future<void> _changePassword(BuildContext context, Account account) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final answer = await _askPasswords(context, title: l.changePassword, withNew: true);
    if (answer == null) return;
    final [current, fresh] = answer.split('\u0000');
    if (fresh.length < 8) {
      messenger.showSnackBar(SnackBar(content: Text(l.errWeakPassword)));
      return;
    }
    try {
      final s = await AccountApi(account.server).changePassword(token: account.token, current: current, password: fresh);
      await ref.read(accountProvider.notifier).set(
            Account(server: account.server, token: s.token, email: s.email, name: s.name),
          );
      messenger.showSnackBar(SnackBar(content: Text(l.passwordChanged)));
    } on AccountException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(_message(e))));
    }
  }

  Future<void> _deleteAccount(BuildContext context, Account account) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final password = await _askPasswords(context, title: l.deleteAccount, body: l.deleteAccountBody);
    if (password == null) return;
    try {
      await AccountApi(account.server).deleteAccount(token: account.token, password: password);
      await ref.read(syncLedgerProvider).reset();
      await ref.read(accountProvider.notifier).set(null);
      messenger.showSnackBar(SnackBar(content: Text(l.accountDeleted)));
    } on AccountException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(_message(e))));
    }
  }
}
