/// Plain data classes of the account feature.
///
/// They contain no Firebase types, so screens and tests can use them without
/// a backend. `PartyAccount` maps Firestore documents to these classes.
library;

/// Public profile: Firebase user ID and unique username.
class ProfileName {
  const ProfileName(this.id, this.name);

  final String id;
  final String name;
}

/// Friend request or accepted friendship seen from the signed-in user.
class Friendship {
  const Friendship(
    this.id,
    this.profile, {
    required this.incoming,
    required this.accepted,
  });

  final String id;
  final ProfileName profile;

  /// `true` if the other person sent the request.
  final bool incoming;
  final bool accepted;
}

/// Result of one finished round for one player.
class RoundResult {
  const RoundResult(
    this.game,
    this.won,
    this.crew,
    this.role,
    this.eliminated,
    this.date,
  );

  /// `GameStyle.name`: `bluff`, `imposter` or `bomb`.
  final String game;
  final bool won;

  /// User IDs of everyone who played the round.
  final List<String> crew;

  /// `player`, `judge` or `imposter`.
  final String role;
  final bool eliminated;
  final DateTime date;
}

/// Thrown when a username is already reserved.
class UsernameTaken implements Exception {
  const UsernameTaken();
}

/// Usernames have 3–24 characters: lowercase letters, digits or `_`.
bool validUsername(String value) =>
    RegExp(r'^[a-z0-9_]{3,24}$').hasMatch(value);
