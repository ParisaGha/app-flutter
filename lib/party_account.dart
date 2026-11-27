import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PartyAccount {
  PartyAccount._();

  static const _project = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const _sender = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const _emulatorHost = String.fromEnvironment('FIREBASE_EMULATOR_HOST');
  static FirebaseFirestore? _client;
  static final _prefs = SharedPreferencesAsync();
  static Future<void> _roundWrites = Future.value();
  static String? _rosterOwner;
  static Map<String, String> _knownPlayers = {};
  static Map<String, String> _knownGuests = {};
  static Future<Map<String, String>>? _guestIds;
  static Map<String, String> _friendshipsByPlayer = {};

  static FirebaseFirestore? get client => _client;
  static FirebaseAuth get auth => FirebaseAuth.instance;
  static String? get userId => _client == null ? null : auth.currentUser?.uid;

  static Future<void> initialize() async {
    final local = !kReleaseMode && _emulatorHost.isNotEmpty;
    if (!local &&
        [_project, _apiKey, _appId, _sender].any((value) => value.isEmpty)) {
      return;
    }
    await Firebase.initializeApp(
      options: FirebaseOptions(
        projectId: local ? 'demo-prove-it' : _project,
        apiKey: local ? 'demo-api-key' : _apiKey,
        appId: local ? '1:1234567890:android:demo' : _appId,
        messagingSenderId: local ? '1234567890' : _sender,
        authDomain: local ? null : '$_project.firebaseapp.com',
      ),
    );
    _client = FirebaseFirestore.instance;
    if (local) {
      await auth.useAuthEmulator(_emulatorHost, 9099);
      _client!.useFirestoreEmulator(_emulatorHost, 8080);
    }
  }

  static Future<String?> username() async {
    final doc = await _client!.collection('profiles').doc(userId!).get();
    return doc.data()?['username'] as String?;
  }

  static Future<void> createProfile(String username) async {
    final user = userId!;
    final name = _client!.collection('usernames').doc(username);
    if ((await name.get()).exists) throw const UsernameTaken();
    final batch = _client!.batch();
    batch.set(_client!.collection('profiles').doc(user), {
      'username': username,
    });
    batch.set(name, {'uid': user});
    await batch.commit();
  }

  static Future<List<ProfileName>> search(String name) async {
    final docs = await _client!
        .collection('usernames')
        .orderBy(FieldPath.documentId)
        .startAt([name])
        .endAt(['$name\uf8ff'])
        .limit(20)
        .get();
    return [
      for (final doc in docs.docs)
        if (doc.data()['uid'] != userId)
          ProfileName(doc.data()['uid'] as String, doc.id),
    ];
  }

  static Future<List<Friendship>> friendships() async {
    final me = userId!;
    final snapshot = await _client!
        .collection('friendships')
        .where('members', arrayContains: me)
        .get();
    final records = await Future.wait(
      snapshot.docs.map((doc) async {
        final row = doc.data();
        final incoming = row['recipient'] == me;
        final other = row[incoming ? 'sender' : 'recipient'] as String;
        final profile = await _client!.collection('profiles').doc(other).get();
        final name = profile.data()?['username'] as String?;
        if (name == null) return null;
        return Friendship(
          doc.id,
          ProfileName(other, name),
          incoming: incoming,
          accepted: row['accepted'] == true,
        );
      }),
    );
    return records.whereType<Friendship>().toList()
      ..sort((a, b) => a.profile.name.compareTo(b.profile.name));
  }

  static Future<List<ProfileName>> roster() async {
    final owner = userId!;
    final me = await username();
    final friends = await friendships();
    if (owner != userId) return [];
    final participants = [
      if (me != null) ProfileName(owner, me),
      for (final friend in friends)
        if (friend.accepted) friend.profile,
    ];
    _rosterOwner = owner;
    _knownPlayers = {for (final person in participants) person.name: person.id};
    _friendshipsByPlayer = {
      for (final friend in friends)
        if (friend.accepted) friend.profile.id: friend.id,
    };
    return participants;
  }

  static Future<List<String>> playerNames() async {
    if (_client == null) {
      return await SharedPreferencesAsync().getStringList('players') ?? [];
    }
    return (await gameRoster()).map((player) => player.name).toList();
  }

  static bool isGuest(String name) => _knownGuests.containsKey(name);

  static Future<List<ProfileName>> gameRoster() async {
    final profiles = await roster();
    final guests = await _prefs.getStringList('players') ?? [];
    final ids = await (_guestIds ??= _loadGuestIds());
    final labels = profiles.map((person) => person.name.toLowerCase()).toSet();
    final guestProfiles = <ProfileName>[];
    var changed = false;
    for (final guest in guests) {
      var label = guest;
      while (!labels.add(label.toLowerCase())) {
        label += ' (Gast)';
      }
      final id = ids.putIfAbsent(guest, () {
        changed = true;
        return 'guest-${newRoundId()}';
      });
      guestProfiles.add(ProfileName(id, label));
    }
    _knownGuests = {for (final guest in guestProfiles) guest.name: guest.id};
    if (changed) await _prefs.setString('guest_player_ids', jsonEncode(ids));
    return [...profiles, ...guestProfiles];
  }

  static Future<Map<String, String>> _loadGuestIds() async {
    final stored = await _prefs.getString('guest_player_ids');
    return stored == null
        ? {}
        : Map<String, String>.from(jsonDecode(stored) as Map);
  }

  static Future<void> invite(String person) async {
    final user = userId!;
    await _client!.collection('friendships').doc('$user~$person').set({
      'sender': user,
      'recipient': person,
      'members': [user, person],
      'accepted': false,
    });
  }

  static Future<void> accept(String id) =>
      _client!.collection('friendships').doc(id).update({'accepted': true});

  static Future<void> removeFriendship(String id) =>
      _client!.collection('friendships').doc(id).delete();

  static Future<void> deleteAccount(String password) async {
    final user = auth.currentUser!;
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: user.email!, password: password),
    );
    await _empty(
      _client!.collection('roundResults').where('player', isEqualTo: user.uid),
    );
    await _empty(
      _client!
          .collection('friendships')
          .where('members', arrayContains: user.uid),
    );
    final name = await username();
    if (name != null) {
      final batch = _client!.batch();
      batch.delete(_client!.collection('usernames').doc(name));
      batch.delete(_client!.collection('profiles').doc(user.uid));
      await batch.commit();
    }
    await user.delete();
  }

  static Future<void> _empty(Query<Map<String, dynamic>> query) async {
    while (true) {
      final docs =
          (await query.limit(200).get(const GetOptions(source: Source.server)))
              .docs;
      if (docs.isEmpty) return;
      final batch = _client!.batch();
      for (final doc in docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  static Future<List<RoundResult>> results() async {
    await syncRounds();
    final results = <RoundResult>[];
    const pageSize = 200;
    final player = userId!;
    final query = _client!
        .collection('roundResults')
        .where('player', isEqualTo: player)
        .orderBy('createdAt', descending: true)
        .limit(pageSize);
    var page = await query.get();
    while (true) {
      results.addAll(page.docs.map((doc) => RoundResult.fromRow(doc.data())));
      if (page.docs.length < pageSize) return results;
      page = await query.startAfterDocument(page.docs.last).get();
    }
  }

  static Future<void> record(
    String round,
    String game,
    List<String> players,
    List<String> winners, {
    List<String> specialRoles = const [],
    List<String> eliminated = const [],
  }) async {
    if (_client == null || userId == null) return;
    final host = userId!;
    final ids = _rosterOwner == host
        ? {..._knownPlayers, ..._knownGuests}
        : <String, String>{};
    if (!players.every(ids.containsKey) ||
        !players.any(_knownPlayers.containsKey)) {
      return;
    }
    final params = {
      'id': round,
      'game': game,
      'host': host,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
      'friendships': _friendshipsByPlayer,
      'players': players.map((name) => ids[name]!).toList(),
      'winners': winners.map((name) => ids[name]!).toList(),
      'special': specialRoles.map((name) => ids[name]!).toList(),
      'eliminated': eliminated.map((name) => ids[name]!).toList(),
    };
    await _queueRoundWork(() async {
      final key = _roundKey(host);
      final pending = await _prefs.getStringList(key) ?? [];
      await _prefs.setStringList(key, [...pending, jsonEncode(params)]);
      await _uploadRounds(host);
    });
  }

  static String _roundKey(String host) => "spark_pending_rounds_$host";

  static Future<void> _queueRoundWork(Future<void> Function() action) {
    final queued = _roundWrites.then((_) => action());
    _roundWrites = queued.then<void>(
      (_) {},
      onError: (Object error, StackTrace _) {
        debugPrint('Round sync will retry: $error');
      },
    );
    return _roundWrites;
  }

  static Future<void> syncRounds() {
    final host = userId;
    return host == null
        ? Future.value()
        : _queueRoundWork(() => _uploadRounds(host));
  }

  static Future<void> _uploadRounds(String host) async {
    final key = _roundKey(host);
    final pending = await _prefs.getStringList(key) ?? [];
    while (pending.isNotEmpty && host == userId) {
      await _saveRound(jsonDecode(pending.first) as Map<String, dynamic>);
      pending.removeAt(0);
      await _prefs.setStringList(key, pending);
    }
  }

  static Future<void> _saveRound(Map<String, dynamic> data) async {
    final host = data['host'] as String;
    final id = data['id'] as String;
    final game = data['game'] as String;
    final players = List<String>.from(data['players'] as List);
    final winners = List<String>.from(data['winners'] as List);
    final special = List<String>.from(data['special'] as List);
    final eliminated = List<String>.from(data['eliminated'] as List);
    final friends = Map<String, String>.from(data['friendships'] as Map);
    for (final player in players) {
      if (host != userId) return;
      if (player != host && !friends.containsKey(player)) continue;
      try {
        await _client!.collection('roundResults').doc('$host~$id~$player').set({
          'host': host,
          'round': id,
          'player': player,
          'friendship': friends[player] ?? '',
          'game': game,
          'role': special.contains(player)
              ? (game == 'imposter' ? 'imposter' : 'judge')
              : 'player',
          'won': winners.contains(player),
          'eliminated': eliminated.contains(player),
          'crew': players,
          'createdAt': Timestamp.fromMillisecondsSinceEpoch(
            data['createdAt'] as int,
          ),
        });
      } on FirebaseException catch (error) {
        if (error.code != 'permission-denied' || host != userId) rethrow;
        // A friendship removed since the round was played cannot receive the result.
      }
    }
  }

  static Future<void> clearPendingRounds(String host) =>
      _queueRoundWork(() => _prefs.remove(_roundKey(host)));

  static String newRoundId() {
    final rng = Random.secure();
    String digits(int length) =>
        List.generate(length, (_) => rng.nextInt(16).toRadixString(16)).join();
    return '${digits(8)}-${digits(4)}-4${digits(3)}-8${digits(3)}-${digits(12)}';
  }
}

class ProfileName {
  const ProfileName(this.id, this.name);

  final String id;
  final String name;
}

class Friendship {
  const Friendship(
    this.id,
    this.profile, {
    required this.incoming,
    required this.accepted,
  });
  final String id;
  final ProfileName profile;
  final bool incoming;
  final bool accepted;
}

class RoundResult {
  const RoundResult(
    this.game,
    this.won,
    this.crew,
    this.role,
    this.eliminated,
    this.date,
  );

  factory RoundResult.fromRow(Map<String, dynamic> row) => RoundResult(
    row['game'] as String,
    row['won'] as bool,
    List<String>.from(row['crew'] as List),
    row['role'] as String,
    row['eliminated'] as bool,
    (row['createdAt'] as Timestamp).toDate().toLocal(),
  );

  final String game;
  final bool won;
  final List<String> crew;
  final String role;
  final bool eliminated;
  final DateTime date;
}

class UsernameTaken implements Exception {
  const UsernameTaken();
}
