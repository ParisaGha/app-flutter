import 'dart:math';

/// Creates random IDs in UUID v4 format for rounds and guest players.
abstract final class RoundId {
  static final _random = Random.secure();

  /// Returns a new random ID, for example `3f2a…-4…-8…`.
  static String generate() {
    String digits(int length) => List.generate(
      length,
      (_) => _random.nextInt(16).toRadixString(16),
    ).join();
    return '${digits(8)}-${digits(4)}-4${digits(3)}-8${digits(3)}-${digits(12)}';
  }
}
