import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/friends_service.dart';
import 'friend_profile_screen.dart';

const _bg = Color(0xFF0D0D12);
const _card = Color(0xFF17171F);
const _purple = Color(0xFF8E2DE2);

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  String? _username;
  bool _loading = true;
  List<FriendRequest> _friends = [];
  List<FriendRequest> _incoming = [];
  Set<String> _outgoing = {};

  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  List<PublicProfile> _results = [];
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _load();
    FriendsService.markSeen();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final name = await FriendsService.getMyUsername();
      if (name != null) {
        final all = await FriendsService.loadAll();
        _friends = all.friends;
        _incoming = all.incoming;
        _outgoing = all.outgoingIds;
      }
      _username = name;
    } catch (e) {
      debugPrint('Freunde laden fehlgeschlagen: $e');
    }
    if (mounted) setState(() => _loading = false);
  }

  void _onSearchChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      if (q.trim().length < 2) {
        if (mounted) setState(() => _results = []);
        return;
      }
      setState(() => _searching = true);
      try {
        final r = await FriendsService.search(q);
        if (mounted) setState(() => _results = r);
      } finally {
        if (mounted) setState(() => _searching = false);
      }
    });
  }

  void _snack(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  Future<void> _sendRequest(PublicProfile p) async {
    try {
      await FriendsService.sendRequest(p.id);
      setState(() => _outgoing.add(p.id));
      _snack('Anfrage an ${p.username} gesendet');
    } catch (e) {
      _snack('Anfrage nicht möglich (evtl. schon angefragt)');
    }
  }

  Future<void> _accept(FriendRequest r) async {
    await FriendsService.accept(r.friendshipId);
    _load();
  }

  Future<void> _decline(FriendRequest r) async {
    await FriendsService.remove(r.friendshipId);
    _load();
  }

  Future<void> _removeFriend(FriendRequest r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _card,
        title: Text('${r.profile.username} entfernen?',
            style: const TextStyle(color: Colors.white)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Entfernen',
                  style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (ok == true) {
      await FriendsService.remove(r.friendshipId);
      _load();
    }
  }

  Future<void> _pickUsername() async {
    final ctrl = TextEditingController(text: _username ?? '');
    String? error;
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: _card,
          title: const Text('Benutzername', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Damit dich Freunde finden können. 3–20 Zeichen, nur Kleinbuchstaben, Zahlen und _.',
                style: TextStyle(color: Colors.white54, fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  prefixText: '@',
                  prefixStyle: const TextStyle(color: Colors.white54),
                  errorText: error,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Abbrechen')),
            TextButton(
              onPressed: () async {
                final res = await FriendsService.setUsername(ctrl.text);
                switch (res) {
                  case UsernameResult.ok:
                    if (ctx.mounted) Navigator.pop(ctx, ctrl.text.trim().toLowerCase());
                  case UsernameResult.invalid:
                    setD(() => error = 'Nur a–z, 0–9 und _, 3–20 Zeichen');
                  case UsernameResult.taken:
                    setD(() => error = 'Schon vergeben');
                  case UsernameResult.error:
                    setD(() => error = 'Fehler, bitte nochmal versuchen');
                }
              },
              child: const Text('Speichern'),
            ),
          ],
        ),
      ),
    );
    if (name != null) {
      setState(() => _loading = true);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Freunde'),
        actions: [
          if (_username != null)
            TextButton(
              onPressed: _pickUsername,
              child: Text('@$_username',
                  style: const TextStyle(color: Colors.white54)),
            ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _username == null
                ? _buildNoUsername()
                : RefreshIndicator(
                    onRefresh: _load,
                    child: _buildContent(),
                  ),
      ),
    );
  }

  Widget _buildNoUsername() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.group_outlined, color: Colors.white38, size: 64),
          const SizedBox(height: 16),
          const Text('Leg einen Benutzernamen fest',
              style: TextStyle(
                  color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
            'Darüber können dich Freunde finden und dein Level, deinen Streak und deine besten Badges sehen.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _pickUsername,
              style: ElevatedButton.styleFrom(
                backgroundColor: _purple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Benutzernamen wählen',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String t) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 10),
        child: Text(t,
            style: const TextStyle(
                color: Colors.white38,
                fontSize: 11,
                letterSpacing: 1,
                fontWeight: FontWeight.bold)),
      );

  Widget _buildContent() {
    final friendIds = _friends.map((f) => f.profile.id).toSet();
    final incomingIds = _incoming.map((f) => f.profile.id).toSet();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        TextField(
          controller: _searchCtrl,
          onChanged: _onSearchChanged,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Benutzername suchen …',
            hintStyle: const TextStyle(color: Colors.white38),
            prefixIcon: const Icon(Icons.search, color: Colors.white38),
            suffixIcon: _searching
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                : null,
            filled: true,
            fillColor: _card,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        if (_results.isNotEmpty) ...[
          _section('SUCHERGEBNISSE'),
          for (final p in _results)
            _PersonTile(
              profile: p,
              trailing: friendIds.contains(p.id)
                  ? const _StatusText('Befreundet')
                  : _outgoing.contains(p.id)
                      ? const _StatusText('Angefragt')
                      : incomingIds.contains(p.id)
                          ? const _StatusText('Hat dich angefragt')
                          : IconButton(
                              icon: const Icon(Icons.person_add_alt_1,
                                  color: Colors.cyanAccent),
                              onPressed: () => _sendRequest(p),
                            ),
            ),
        ] else if (_searchCtrl.text.trim().length >= 2 && !_searching) ...[
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Text('Niemand gefunden.',
                style: TextStyle(color: Colors.white38)),
          ),
        ],
        if (_incoming.isNotEmpty) ...[
          _section('ANFRAGEN'),
          for (final r in _incoming)
            _PersonTile(
              profile: r.profile,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white38),
                    onPressed: () => _decline(r),
                  ),
                  IconButton(
                    icon: const Icon(Icons.check_circle, color: Colors.greenAccent),
                    onPressed: () => _accept(r),
                  ),
                ],
              ),
            ),
        ],
        _section('FREUNDE (${_friends.length})'),
        if (_friends.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white12),
            ),
            child: const Text(
              'Noch keine Freunde. Such oben nach einem Benutzernamen und schick eine Anfrage.',
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
          )
        else
          for (final f in _friends)
            _PersonTile(
              profile: f.profile,
              showStreak: true,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => FriendProfileScreen(profile: f.profile),
              )),
              onLongPress: () => _removeFriend(f),
              trailing: const Icon(Icons.chevron_right, color: Colors.white24),
            ),
        if (_friends.isNotEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Lange drücken zum Entfernen',
                style: TextStyle(color: Colors.white24, fontSize: 11)),
          ),
      ],
    );
  }
}

class _StatusText extends StatelessWidget {
  final String text;
  const _StatusText(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Text(text,
            style: const TextStyle(color: Colors.white38, fontSize: 12)),
      );
}

class _PersonTile extends StatelessWidget {
  final PublicProfile profile;
  final Widget trailing;
  final bool showStreak;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const _PersonTile({
    required this.profile,
    required this.trailing,
    this.showStreak = false,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [Colors.cyanAccent, _purple]),
                  ),
                  child: Text(profile.username[0].toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('@${profile.username}',
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(
                        showStreak
                            ? 'Level ${profile.level} · 🔥 ${profile.streak}'
                            : 'Level ${profile.level}',
                        style: const TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
