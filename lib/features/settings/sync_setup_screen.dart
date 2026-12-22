import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../app/services.dart';
import '../../core/design/icons.dart';
import '../../core/design/springs.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/errors/messages.dart';
import '../../core/widgets/basics.dart';
import '../../data/repositories/settings_repository.dart';
import '../../engine/sync/setup/management_api.dart';
import '../../engine/sync/sync_engine.dart';
import '../common/art_glow.dart';
import '../common/toast.dart';

enum _Step { intro, choose, createProject, token, pickProject, settingUp, manual, pair, login, deviceName, done }

/// Guided sync setup (spec 07 §2 and §4). One action per screen; the
/// access token lives only in memory for the duration of the flow.
class SyncSetupScreen extends ConsumerStatefulWidget {
  const SyncSetupScreen({this.pairPayload, super.key});

  /// A `yfmp://pair` link opened from outside; skips to sign-in.
  final String? pairPayload;

  @override
  ConsumerState<SyncSetupScreen> createState() => _SyncSetupScreenState();
}

class _SyncSetupScreenState extends ConsumerState<SyncSetupScreen> {
  _Step _step = _Step.intro;
  final _history = <_Step>[];
  ManagementApi? _api;
  List<SupabaseProject> _projects = const [];
  SupabaseProject? _project;
  String? _url;
  String? _key;
  bool _newAccount = false;
  bool _busy = false;
  String? _error;
  final _progress = <String, bool>{};
  Timer? _poll;

  final _token = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _password2 = TextEditingController();
  final _pairText = TextEditingController();
  final _manualUrl = TextEditingController();
  final _manualKey = TextEditingController();
  final _device = TextEditingController();
  bool _showToken = false;
  bool _showPassword = false;

  @override
  void initState() {
    super.initState();
    final s = ref.read(servicesProvider);
    final name = s.settings.get(Settings.deviceName);
    _device.text = name.isEmpty ? defaultDeviceName() : name;
    final pair = widget.pairPayload == null ? null : PairCode.parse(widget.pairPayload!);
    if (pair != null) {
      _url = pair.url;
      _key = pair.key;
      _step = _Step.login;
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    _api?.forget();
    for (final c in [_token, _email, _password, _password2, _pairText, _manualUrl, _manualKey, _device]) {
      c.dispose();
    }
    super.dispose();
  }

  void _go(_Step next) {
    // Steps finish after network calls; the screen may be gone by then.
    if (!mounted) return;
    setState(() {
      _history.add(_step);
      _step = next;
      _error = null;
    });
  }

  bool _back() {
    if (_busy || _history.isEmpty) return false;
    setState(() {
      _step = _history.removeLast();
      _error = null;
    });
    return true;
  }

  Future<void> _run(Future<void> Function() body) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await body();
    } on SetupFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = _authMessage(e));
    } on Object catch (e) {
      if (mounted) setState(() => _error = userMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _authMessage(AuthException e) {
    final m = e.message.toLowerCase();
    if (m.contains('invalid login') || m.contains('invalid credentials')) return 'That email and password didn’t match.';
    if (m.contains('already registered') || m.contains('already exists')) return 'There’s already a login on this project. Use “I already use YFMP sync” to sign in.';
    if (m.contains('signups not allowed') || m.contains('signup is disabled')) return 'New logins are turned off on this project. Sign in with the login you made.';
    if (m.contains('password')) return 'Use a password with at least 10 characters.';
    return e.message;
  }

  // ---------------------------------------------------------------- actions

  Future<void> _checkToken() => _run(() async {
    final t = _token.text.trim();
    if (!ManagementApi.looksLikeToken(t)) throw const SetupFailure('That doesn’t look like an access token. It starts with sbp_.');
    _api?.forget();
    _api = ManagementApi(t);
    _token.clear();
    _projects = await _api!.projects();
    _go(_Step.pickProject);
    _startPolling();
  });

  void _startPolling() {
    _poll?.cancel();
    _poll = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (_step != _Step.pickProject || _api == null) return;
      if (_projects.every((p) => p.healthy || p.paused)) return;
      try {
        final list = await _api!.projects();
        if (mounted) setState(() => _projects = list);
      } on Object {
        // Keep the last list; the next tick retries.
      }
    });
  }

  Future<void> _setUp(SupabaseProject p) async {
    _project = p;
    _progress
      ..clear()
      ..addAll({'Read the project’s keys': false, 'Create the sync tables': false, 'Set up logins': false});
    _go(_Step.settingUp);
    await _run(() async {
      final api = _api!;
      _key = await api.publishableKey(p.ref);
      _url = p.url;
      if (mounted) setState(() => _progress['Read the project’s keys'] = true);
      await api.applyMigrations(p.ref, loadAssetText);
      if (mounted) setState(() => _progress['Create the sync tables'] = true);
      await api.configureAuth(p.ref, disableSignup: false);
      if (mounted) setState(() => _progress['Set up logins'] = true);
      _newAccount = true;
      _go(_Step.login);
    });
  }

  Future<void> _login() => _run(() async {
    final email = _email.text.trim();
    final pw = _password.text;
    if (!email.contains('@')) throw const SetupFailure('Enter an email address. Nothing is sent to it.');
    if (pw.length < 10) throw const SetupFailure('Use a password with at least 10 characters.');
    if (_newAccount && pw != _password2.text) throw const SetupFailure('The passwords don’t match.');
    final s = ref.read(servicesProvider);
    await s.sync.connect(url: _url!, key: _key!, email: email, password: pw, signUp: _newAccount);
    _password.clear();
    _password2.clear();
    if (_newAccount && _api != null && _project != null) {
      // Nobody else can ever sign up to this project.
      await _api!.configureAuth(_project!.ref, disableSignup: true);
    }
    _api?.forget();
    _api = null;
    _go(_Step.deviceName);
  });

  Future<void> _finish() => _run(() async {
    final s = ref.read(servicesProvider);
    final name = _device.text.trim().isEmpty ? defaultDeviceName() : _device.text.trim();
    await s.settings.set(Settings.deviceName, name);
    await s.connect.start();
    _go(_Step.done);
  });

  void _usePair(String raw) {
    final code = PairCode.parse(raw);
    if (code == null) {
      setState(() => _error = 'That code didn’t work. Copy it again from Settings › Sync on your other device.');
      return;
    }
    _url = code.url;
    _key = code.key;
    _newAccount = false;
    _go(_Step.login);
  }

  // ------------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (title, body) = _content(context);
    return PopScope(
      canPop: _history.isEmpty && !_busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: c.bg,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: YIconButton(
            icon: _history.isEmpty ? YIcons.close : YIcons.back,
            label: _history.isEmpty ? 'Close' : 'Back',
            onPressed: () {
              if (!_back()) context.pop();
            },
          ),
          title: Text(
            'Sync',
            style: TypeScale.headline.copyWith(color: c.text1, fontWeight: FontWeight.w700),
          ),
        ),
        body: Stack(
          children: [
            const Positioned(left: 0, right: 0, top: 0, child: ArtGlow()),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: AnimatedSwitcher(
                    duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 420),
                    switchInCurve: YCurves.glide,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, a) => FadeTransition(
                      opacity: a,
                      child: SlideTransition(
                        position: Tween(begin: const Offset(0, 0.03), end: Offset.zero).animate(a),
                        child: child,
                      ),
                    ),
                    child: ListView(
                      key: ValueKey(_step),
                      padding: const EdgeInsets.fromLTRB(Space.xl, Space.xl, Space.xl, Space.x4),
                      children: [
                        Text(
                          title,
                          style: TypeScale.largeTitle.copyWith(color: c.text1, fontWeight: FontWeight.w800, letterSpacing: -0.8, height: 1.1),
                        ),
                        const SizedBox(height: Space.l),
                        ...body,
                        if (_error != null) ...[
                          const SizedBox(height: Space.l),
                          Container(
                            padding: const EdgeInsets.all(Space.m),
                            decoration: BoxDecoration(color: c.danger.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(Radii.control)),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(YIcons.error, color: c.danger, size: 20),
                                const SizedBox(width: Space.s),
                                Expanded(
                                  child: Text(_error!, style: TypeScale.callout.copyWith(color: c.text1)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _p(String text) => Padding(
    padding: const EdgeInsets.only(bottom: Space.m),
    child: Text(text, style: TypeScale.body.copyWith(color: context.colors.text2)),
  );

  Widget _what(String text) => _Disclosure(title: 'What is this?', child: _p(text));

  Widget _primary(String label, VoidCallback? onPressed) => Padding(
    padding: const EdgeInsets.only(top: Space.l),
    child: SizedBox(
      width: double.infinity,
      child: YButton(label: label, loading: _busy, onPressed: _busy ? null : onPressed),
    ),
  );

  Widget _secondary(String label, VoidCallback? onPressed, {IconData? icon}) => Padding(
    padding: const EdgeInsets.only(top: Space.s),
    child: SizedBox(
      width: double.infinity,
      child: YButton(label: label, icon: icon, kind: YButtonKind.secondary, onPressed: _busy ? null : onPressed),
    ),
  );

  InputDecoration _input(String label, {Widget? suffix, String? hint}) {
    final c = context.colors;
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixIcon: suffix,
      labelStyle: TypeScale.body.copyWith(color: c.text2),
    );
  }

  (String, List<Widget>) _content(BuildContext context) {
    final c = context.colors;
    switch (_step) {
      case _Step.intro:
        return (
          'Keep everything in sync',
          [
            _p('Sync keeps your library, playlists, likes, history and settings the same on all your devices, and lets them control each other.'),
            _p('It uses your own free Supabase project, so your data stays yours. No YFMP account, no servers of ours.'),
            _what(
              'Supabase is a hosted database with a free plan. YFMP stores your library in your project and nowhere else. A free project pauses after a week without use; YFMP keeps it awake while you listen, and you can restore it with your data intact.',
            ),
            _primary('Continue', () => _go(_Step.choose)),
          ],
        );
      case _Step.choose:
        return (
          'Is this your first device?',
          [_primary('Set up sync for the first time', () => _go(_Step.createProject)), _secondary('I already use YFMP sync', () => _go(_Step.pair), icon: YIcons.qr)],
        );
      case _Step.createProject:
        return (
          'Create a Supabase project',
          [
            _p('Sign up at Supabase (free) and create a project. Any name and a region near you is fine. Save the database password somewhere; YFMP won’t need it.'),
            _what('New projects take a minute or two to start. You can continue while it starts.'),
            _secondary('Open Supabase', () => launchUrl(Uri.parse('https://supabase.com/dashboard/new'), mode: LaunchMode.externalApplication), icon: YIcons.share),
            _primary('I’ve made one', () => _go(_Step.token)),
            Padding(
              padding: const EdgeInsets.only(top: Space.s),
              child: YButton(label: 'I’d rather not use a token', kind: YButtonKind.tertiary, onPressed: () => _go(_Step.manual)),
            ),
          ],
        );
      case _Step.token:
        return (
          'Create an access token',
          [
            _p('In Supabase, open Account › Access Tokens and generate a token. Paste it here.'),
            _what('YFMP uses the token once to create its tables and login settings in your project, then forgets it. It is never saved on this device.'),
            _secondary('Open token page', () => launchUrl(Uri.parse('https://supabase.com/dashboard/account/tokens'), mode: LaunchMode.externalApplication), icon: YIcons.share),
            const SizedBox(height: Space.l),
            TextField(
              controller: _token,
              obscureText: !_showToken,
              autocorrect: false,
              enableSuggestions: false,
              onSubmitted: (_) => _checkToken(),
              decoration: _input(
                'Access token',
                hint: 'sbp_…',
                suffix: YIconButton(
                  icon: _showToken ? YIcons.hidden : YIcons.visible,
                  label: _showToken ? 'Hide token' : 'Show token',
                  size: 18,
                  onPressed: () => setState(() => _showToken = !_showToken),
                ),
              ),
            ),
            _primary('Continue', _checkToken),
          ],
        );
      case _Step.pickProject:
        return (
          'Pick your project',
          [
            if (_projects.isEmpty) _p('No projects yet. Create one in Supabase, then come back.'),
            if (_projects.isNotEmpty)
              SettingsGroup(
                children: [
                  for (final p in _projects)
                    SettingsTile(
                      title: p.name,
                      subtitle: p.healthy ? p.region : (p.paused ? 'Paused. Restore it in Supabase first.' : 'Starting…'),
                      trailing: p.healthy || p.paused ? null : SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: c.text1)),
                      onTap: p.healthy && !_busy ? () => _setUp(p) : null,
                    ),
                ],
              ),

            _secondary(
              'Refresh',
              () => _run(() async {
                final list = await _api!.projects();
                if (mounted) setState(() => _projects = list);
              }),
              icon: YIcons.refresh,
            ),
          ],
        );
      case _Step.settingUp:
        return (
          'Setting up ${_project?.name ?? ''}',
          [
            for (final e in _progress.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.s),
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: 24,
                      child: AnimatedSwitcher(
                        duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 360),
                        switchInCurve: YCurves.spring,
                        transitionBuilder: (child, a) => ScaleTransition(
                          scale: a,
                          child: FadeTransition(opacity: a, child: child),
                        ),
                        child: e.value
                            ? Icon(YIcons.checkCircle, key: const ValueKey('done'), color: c.success)
                            : (_busy
                                  ? Padding(
                                      key: const ValueKey('busy'),
                                      padding: const EdgeInsets.all(2),
                                      child: CircularProgressIndicator(strokeWidth: 2.5, strokeCap: StrokeCap.round, color: c.text1),
                                    )
                                  : Icon(YIcons.error, key: const ValueKey('stopped'), color: c.text3)),
                      ),
                    ),
                    const SizedBox(width: Space.m),
                    Expanded(
                      child: Text(e.key, style: TypeScale.body.copyWith(color: c.text1)),
                    ),
                  ],
                ),
              ),
            if (_error != null && !_busy) _primary('Try again', () => _setUp(_project!)),
          ],
        );
      case _Step.manual:
        return (
          'Set up by hand',
          [
            _p('1. In your project’s SQL editor, run the YFMP setup SQL.'),
            _secondary('Copy setup SQL', () async {
              final sql = await loadAssetText('supabase/migrations/0001_init.sql');
              await Clipboard.setData(ClipboardData(text: sql));
              showToast('SQL copied');
            }, icon: YIcons.copy),
            const SizedBox(height: Space.l),
            _p('2. In Authentication › Sign In / Providers: turn on Email, turn off “Confirm email”, and set the minimum password length to 10.'),
            _p('3. From Project Settings › API, copy the project URL and the publishable key.'),
            TextField(
              controller: _manualUrl,
              decoration: _input('Project URL', hint: 'https://xxxx.supabase.co'),
              autocorrect: false,
            ),
            const SizedBox(height: Space.s),
            TextField(
              controller: _manualKey,
              decoration: _input('Publishable key', hint: 'sb_publishable_…'),
              autocorrect: false,
            ),
            _primary('Continue', () {
              final url = _manualUrl.text.trim();
              final key = _manualKey.text.trim();
              if (!url.startsWith('https://') || key.length < 20) {
                setState(() => _error = 'Check the project URL and key.');
                return;
              }
              if (key.startsWith('sb_secret_') || key.startsWith('sbp_')) {
                setState(() => _error = 'That’s a secret key. Use the publishable key instead.');
                return;
              }
              _url = url;
              _key = key;
              _newAccount = true;
              _go(_Step.login);
            }),
            _p('After you create your login, turn off “Allow new users to sign up” in Supabase so nobody else can.'),
          ],
        );
      case _Step.pair:
        return (
          'Add this device',
          [
            _p('On a device that already syncs, open Settings › Sync & devices › Add a device.'),
            if (Platform.isAndroid || Platform.isIOS) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(Radii.card),
                child: SizedBox(
                  height: 280,
                  child: MobileScanner(
                    onDetect: (cap) {
                      final raw = cap.barcodes.firstOrNull?.rawValue;
                      if (raw != null && _step == _Step.pair) _usePair(raw);
                    },
                  ),
                ),
              ),
              const SizedBox(height: Space.l),
              _p('Or paste the text code:'),
            ],
            TextField(controller: _pairText, decoration: _input('Pairing code'), autocorrect: false, onSubmitted: _usePair),
            _primary('Continue', () => _usePair(_pairText.text)),
          ],
        );
      case _Step.login:
        return (
          _newAccount ? 'Create your YFMP login' : 'Sign in',
          [
            if (!_newAccount) _p('Project: ${Uri.tryParse(_url ?? '')?.host ?? _url}'),
            if (_newAccount) _p('Use any email you own. Nothing is sent to it; it’s just your login for this project.'),
            AutofillGroup(
              child: Column(
                children: [
                  TextField(controller: _email, keyboardType: TextInputType.emailAddress, autofillHints: const [AutofillHints.email], decoration: _input('Email'), autocorrect: false),
                  const SizedBox(height: Space.s),
                  TextField(
                    controller: _password,
                    obscureText: !_showPassword,
                    autofillHints: [if (_newAccount) AutofillHints.newPassword else AutofillHints.password],
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _newAccount ? null : _login(),
                    decoration: _input(
                      'Password',
                      suffix: YIconButton(
                        icon: _showPassword ? YIcons.hidden : YIcons.visible,
                        label: _showPassword ? 'Hide password' : 'Show password',
                        size: 18,
                        onPressed: () => setState(() => _showPassword = !_showPassword),
                      ),
                    ),
                  ),
                  if (_newAccount) ...[
                    const SizedBox(height: Space.s),
                    _Strength(password: _password.text),
                    const SizedBox(height: Space.s),
                    TextField(controller: _password2, obscureText: !_showPassword, decoration: _input('Password again'), onSubmitted: (_) => _login()),
                  ],
                ],
              ),
            ),
            _primary(_newAccount ? 'Create login' : 'Sign in', _login),
          ],
        );
      case _Step.deviceName:
        return (
          'Name this device',
          [
            _p('Other devices show this name when you play from them.'),
            TextField(controller: _device, decoration: _input('Device name'), maxLength: 40, onSubmitted: (_) => _finish()),
            _primary('Finish', _finish),
          ],
        );
      case _Step.done:
        return (
          'Sync is on',
          [_p('Your library is syncing now. Add your other devices: open YFMP there and scan this code, or paste the text code.'), const PairCodeCard(), _primary('Done', () => context.pop())],
        );
    }
  }
}

class _Strength extends StatelessWidget {
  const _Strength({required this.password});
  final String password;

  static int score(String p) {
    var s = 0;
    if (p.length >= 10) s++;
    if (p.length >= 14) s++;
    if (RegExp('[A-Z]').hasMatch(p) && RegExp('[a-z]').hasMatch(p)) s++;
    if (RegExp(r'\d').hasMatch(p)) s++;
    if (RegExp('[^A-Za-z0-9]').hasMatch(p)) s++;
    return s.clamp(0, 4);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = score(password);
    final label = const ['Too short', 'Weak', 'Okay', 'Good', 'Strong'][s];
    return Row(
      children: [
        for (var i = 0; i < 4; i++)
          Expanded(
            child: Container(
              height: 4,
              margin: const EdgeInsets.only(right: 4),
              decoration: BoxDecoration(color: i < s ? (s <= 1 ? c.danger : c.success) : c.surface3, borderRadius: BorderRadius.circular(2)),
            ),
          ),
        const SizedBox(width: Space.s),
        Text(label, style: TypeScale.footnote.copyWith(color: c.text2)),
      ],
    );
  }
}

/// QR + text pairing code for adding another device (spec 07 §4).
class PairCodeCard extends ConsumerWidget {
  const PairCodeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    return FutureBuilder<PairCode?>(
      future: ref.read(servicesProvider).sync.pairCode(),
      builder: (context, snap) {
        final code = snap.data;
        if (code == null)
          return const SizedBox(
            height: 240,
            child: Center(
              child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2.5, strokeCap: StrokeCap.round)),
            ),
          );
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(Space.l),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(Radii.card)),
              child: QrImageView(data: code.uri, size: 220, backgroundColor: Colors.white),
            ),
            const SizedBox(height: Space.m),
            SelectableText(
              code.text,
              textAlign: TextAlign.center,
              style: TypeScale.footnote.copyWith(color: c.text2, fontFamily: 'monospace'),
            ),
            YButton(
              label: 'Copy code',
              icon: YIcons.copy,
              kind: YButtonKind.tertiary,
              compact: true,
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: code.text));
                showToast('Code copied');
              },
            ),
            Text(
              'The code has no password in it. Your other device still needs your email and password.',
              textAlign: TextAlign.center,
              style: TypeScale.footnote.copyWith(color: c.text3),
            ),
          ],
        );
      },
    );
  }
}

/// A "What is this?" line that opens to show a short explanation, with
/// the chevron turning and the text easing open.
class _Disclosure extends StatefulWidget {
  const _Disclosure({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  State<_Disclosure> createState() => _DisclosureState();
}

class _DisclosureState extends State<_Disclosure> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = context.reduceMotion ? Duration.zero : const Duration(milliseconds: 320);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          button: true,
          expanded: _open,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _open = !_open),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                children: [
                  Text(
                    widget.title,
                    style: TypeScale.callout.copyWith(color: c.accentText, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: Space.xs),
                  AnimatedRotation(
                    turns: _open ? 0.25 : 0,
                    duration: d,
                    curve: YCurves.glide,
                    child: Icon(YIcons.chevronRight, size: 14, color: c.accentText),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: d,
          curve: YCurves.glide,
          alignment: Alignment.topLeft,
          child: _open ? widget.child : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
